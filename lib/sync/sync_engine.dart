import 'dart:convert';

import 'package:drift/drift.dart';

import '../core/utils/uuid_utils.dart';
import '../data/db/app_database.dart';

/// Authoritative Main Phone sync engine and Helper incremental/snapshot applier.
///
/// Conflict & idempotency rules:
/// - **Concurrent edits** (items, categories, store name): latest edit received
///   by the Main Phone wins.
/// - **Edit vs. Delete:** Delete ALWAYS wins, even if an offline edit was made
///   after the delete. Only an explicit Main Phone `item_restore` un-deletes an item.
/// - **Offline sales of a deleted item:** Still saved cleanly (items use soft delete).
/// - **Sales, Voids, Stock Movements:** Strictly idempotent by UUID + partial unique
///   index; repeated or interrupted syncs never duplicate records.
/// - **Negative stock:** Kept cleanly (computed from `stock_movements`).
/// - **Language & display settings:** Never synced (stay per device).
class SyncEngine {
  const SyncEngine._();

  /// Applies a single client mutation on the Main Phone inside a transaction.
  ///
  /// Returns the created/existing [SyncEvent] (or `null` if an incoming stale
  /// edit was suppressed by an existing delete tombstone), plus the latest
  /// authoritative `serverSeq`.
  static Future<({SyncEvent? broadcastEvent, int latestServerSeq})>
      applyMutationOnMain({
    required AppDatabase db,
    required String mutationId,
    required String entityType,
    required String entityId,
    required Map<String, dynamic> payload,
    required String originDeviceId,
  }) async {
    return db.transaction(() async {
      // 1. Strict idempotency by mutationId == eventId
      final existingEvent = await (db.select(db.syncEvents)
            ..where((t) => t.eventId.equals(mutationId)))
          .getSingleOrNull();
      if (existingEvent != null) {
        return (
          broadcastEvent: null,
          latestServerSeq: existingEvent.serverSeq,
        );
      }

      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
      SyncEvent? createdEvent;

      switch (entityType) {
        case 'store_profile':
          final storeName = (payload['store_name'] as String? ?? '').trim();
          final updatedAt = (payload['updated_at'] as num?)?.toInt() ?? nowMs;
          final canonical = <String, Object?>{
            'id': AppDatabase.defaultStoreProfileId,
            'store_name': storeName,
            'updated_by_device_id': originDeviceId,
            'updated_at': updatedAt,
          };
          final seq = await _appendEvent(
            db: db,
            eventId: mutationId,
            entityType: 'store_profile',
            entityId: AppDatabase.defaultStoreProfileId,
            payload: canonical,
            originDeviceId: originDeviceId,
            nowMs: nowMs,
          );
          await db.into(db.storeProfiles).insertOnConflictUpdate(
                StoreProfilesCompanion.insert(
                  id: AppDatabase.defaultStoreProfileId,
                  storeName: Value(storeName),
                  updatedByDeviceId: originDeviceId,
                  updatedAt: updatedAt,
                  serverSeq: Value(seq),
                ),
              );
          createdEvent = await _getEventBySeq(db, seq);
          break;

        case 'category':
          final existing = await (db.select(db.categories)
                ..where((t) => t.id.equals(entityId)))
              .getSingleOrNull();
          final incomingDeleted = payload['is_deleted'] == true;
          // Delete ALWAYS wins over edits on custom categories too
          if (existing != null && existing.isDeleted && !incomingDeleted) {
            return (
              broadcastEvent: null,
              latestServerSeq: await getLatestServerSeq(db),
            );
          }
          final name = (payload['name'] as String? ?? '').trim();
          final iconKey = (payload['icon_key'] as String?) ?? 'tag';
          final isBuiltIn = payload['is_built_in'] == true;
          final builtInKey = payload['built_in_key'] as String?;
          final sortOrder = (payload['sort_order'] as num?)?.toInt() ?? 200;
          final createdAt = (payload['created_at'] as num?)?.toInt() ?? nowMs;
          final deletedAt = incomingDeleted
              ? ((payload['deleted_at'] as num?)?.toInt() ?? nowMs)
              : null;

          final canonical = <String, Object?>{
            'id': entityId,
            'name': name,
            'icon_key': iconKey,
            'is_built_in': isBuiltIn,
            'built_in_key': builtInKey,
            'sort_order': sortOrder,
            'is_deleted': incomingDeleted,
            'deleted_at': deletedAt,
            'device_id': originDeviceId,
            'created_at': existing?.createdAt ?? createdAt,
            'updated_at': nowMs,
          };
          final seq = await _appendEvent(
            db: db,
            eventId: mutationId,
            entityType: 'category',
            entityId: entityId,
            payload: canonical,
            originDeviceId: originDeviceId,
            nowMs: nowMs,
          );
          await db.into(db.categories).insertOnConflictUpdate(
                CategoriesCompanion.insert(
                  id: entityId,
                  name: name,
                  iconKey: iconKey,
                  isBuiltIn: Value(isBuiltIn),
                  builtInKey: Value(builtInKey),
                  sortOrder: Value(sortOrder),
                  isDeleted: Value(incomingDeleted),
                  deletedAt: Value(deletedAt),
                  deviceId: originDeviceId,
                  createdAt: existing?.createdAt ?? createdAt,
                  updatedAt: nowMs,
                  serverSeq: Value(seq),
                ),
              );
          createdEvent = await _getEventBySeq(db, seq);
          break;

        case 'item':
          final existing = await (db.select(db.items)
                ..where((t) => t.id.equals(entityId)))
              .getSingleOrNull();
          // CLARIFICATION #1: Delete ALWAYS wins, even if an offline edit was
          // made after the delete!
          if (existing != null && existing.isDeleted) {
            return (
              broadcastEvent: null,
              latestServerSeq: await getLatestServerSeq(db),
            );
          }

          final canonical = _normalizeItemPayload(
            entityId: entityId,
            payload: payload,
            existing: existing,
            isDeleted: false,
            deletedAt: null,
            restoredAt: existing?.restoredAt,
            originDeviceId: originDeviceId,
            nowMs: nowMs,
          );
          final seq = await _appendEvent(
            db: db,
            eventId: mutationId,
            entityType: 'item',
            entityId: entityId,
            payload: canonical,
            originDeviceId: originDeviceId,
            nowMs: nowMs,
          );
          await _upsertItemFromPayload(db, canonical, seq);
          createdEvent = await _getEventBySeq(db, seq);
          break;

        case 'item_delete':
          final existing = await (db.select(db.items)
                ..where((t) => t.id.equals(entityId)))
              .getSingleOrNull();
          if (existing == null) {
            // Item didn't exist yet on Main Phone; insert tombstone if payload has fields
            if (payload['name'] == null || payload['category_id'] == null) {
              return (
                broadcastEvent: null,
                latestServerSeq: await getLatestServerSeq(db),
              );
            }
          }
          final deletedAt = (payload['deleted_at'] as num?)?.toInt() ?? nowMs;
          final canonical = existing != null
              ? _itemRowToPayload(
                  existing.copyWith(
                    isDeleted: true,
                    deletedAt: Value(deletedAt),
                    deviceId: originDeviceId,
                    updatedAt: nowMs,
                  ),
                )
              : _normalizeItemPayload(
                  entityId: entityId,
                  payload: payload,
                  existing: null,
                  isDeleted: true,
                  deletedAt: deletedAt,
                  restoredAt: null,
                  originDeviceId: originDeviceId,
                  nowMs: nowMs,
                );

          final seq = await _appendEvent(
            db: db,
            eventId: mutationId,
            entityType: 'item_delete',
            entityId: entityId,
            payload: canonical,
            originDeviceId: originDeviceId,
            nowMs: nowMs,
          );
          await _upsertItemFromPayload(db, canonical, seq);
          createdEvent = await _getEventBySeq(db, seq);
          break;

        case 'item_restore':
          // Helpers cannot restore deleted items; ignore if received over wire.
          return (
            broadcastEvent: null,
            latestServerSeq: await getLatestServerSeq(db),
          );

        case 'sale':
          final saleMap = payload['sale'] as Map<String, dynamic>?;
          final itemsList = (payload['items'] as List<dynamic>?) ?? const [];
          final movementsList =
              (payload['movements'] as List<dynamic>?) ?? const [];
          if (saleMap == null) {
            return (
              broadcastEvent: null,
              latestServerSeq: await getLatestServerSeq(db),
            );
          }
          final saleId = saleMap['id'] as String;
          final existingSale = await (db.select(db.sales)
                ..where((t) => t.id.equals(saleId)))
              .getSingleOrNull();
          if (existingSale != null) {
            return (
              broadcastEvent: null,
              latestServerSeq: await getLatestServerSeq(db),
            );
          }

          final seq = await _appendEvent(
            db: db,
            eventId: mutationId,
            entityType: 'sale',
            entityId: saleId,
            payload: payload.cast<String, Object?>(),
            originDeviceId: originDeviceId,
            nowMs: nowMs,
          );
          await _insertSaleBundleIdempotent(
            db: db,
            saleMap: saleMap,
            itemsList: itemsList,
            movementsList: movementsList,
            serverSeq: seq,
          );
          createdEvent = await _getEventBySeq(db, seq);
          break;

        case 'sale_void':
          final saleId = payload['sale_id'] as String? ?? entityId;
          final existingSale = await (db.select(db.sales)
                ..where((t) => t.id.equals(saleId)))
              .getSingleOrNull();
          if (existingSale == null || existingSale.isVoided) {
            return (
              broadcastEvent: null,
              latestServerSeq: await getLatestServerSeq(db),
            );
          }

          final voidedAt = (payload['voided_at'] as num?)?.toInt() ?? nowMs;
          final voidedBy =
              (payload['voided_by_device_id'] as String?) ?? originDeviceId;
          final lines = await (db.select(db.saleItems)
                ..where((t) => t.saleId.equals(saleId)))
              .get();

          final movementsJson = lines.map((line) {
            return <String, Object?>{
              'id': UuidUtils.voidMovementId(line.id),
              'item_id': line.itemId,
              'movement_type': 'void',
              'delta_pieces': line.quantity * line.piecesPerUnit,
              'sale_id': saleId,
              'sale_item_id': line.id,
              'note': 'void_sale',
              'device_id': voidedBy,
              'created_at': voidedAt,
            };
          }).toList();

          final canonical = <String, Object?>{
            'sale_id': saleId,
            'voided_at': voidedAt,
            'voided_by_device_id': voidedBy,
            'movements': movementsJson,
          };

          final seq = await _appendEvent(
            db: db,
            eventId: mutationId,
            entityType: 'sale_void',
            entityId: saleId,
            payload: canonical,
            originDeviceId: originDeviceId,
            nowMs: nowMs,
          );
          await _applyVoidIdempotent(
            db: db,
            saleId: saleId,
            voidedAt: voidedAt,
            voidedBy: voidedBy,
            movements: movementsJson,
            serverSeq: seq,
          );
          createdEvent = await _getEventBySeq(db, seq);
          break;

        case 'stock_movement':
          final movId = payload['id'] as String? ?? entityId;
          final existingMov = await (db.select(db.stockMovements)
                ..where((t) => t.id.equals(movId)))
              .getSingleOrNull();
          if (existingMov != null) {
            return (
              broadcastEvent: null,
              latestServerSeq: await getLatestServerSeq(db),
            );
          }
          final seq = await _appendEvent(
            db: db,
            eventId: mutationId,
            entityType: 'stock_movement',
            entityId: movId,
            payload: payload.cast<String, Object?>(),
            originDeviceId: originDeviceId,
            nowMs: nowMs,
          );
          await _insertMovementIdempotent(db, payload, seq);
          createdEvent = await _getEventBySeq(db, seq);
          break;
      }

      final latestSeq = await getLatestServerSeq(db);
      return (broadcastEvent: createdEvent, latestServerSeq: latestSeq);
    });
  }

  /// Applies a canonical [SyncEvent] map received from the Main Phone onto a
  /// Helper's local SQLite database idempotently.
  static Future<void> applyServerEventOnHelper({
    required AppDatabase db,
    required Map<String, dynamic> eventMap,
  }) async {
    final serverSeq = (eventMap['server_seq'] as num).toInt();
    final entityType = eventMap['entity_type'] as String;
    final payload = eventMap['payload'] as Map<String, dynamic>;

    await db.transaction(() async {
      switch (entityType) {
        case 'store_profile':
          await db.into(db.storeProfiles).insertOnConflictUpdate(
                StoreProfilesCompanion.insert(
                  id: AppDatabase.defaultStoreProfileId,
                  storeName: Value((payload['store_name'] as String?) ?? ''),
                  updatedByDeviceId:
                      (payload['updated_by_device_id'] as String?) ?? '',
                  updatedAt: (payload['updated_at'] as num?)?.toInt() ?? 0,
                  serverSeq: Value(serverSeq),
                ),
              );
          break;

        case 'category':
          await db.into(db.categories).insertOnConflictUpdate(
                CategoriesCompanion.insert(
                  id: payload['id'] as String,
                  name: payload['name'] as String,
                  iconKey: payload['icon_key'] as String,
                  isBuiltIn: Value(payload['is_built_in'] == true),
                  builtInKey: Value(payload['built_in_key'] as String?),
                  sortOrder: Value((payload['sort_order'] as num?)?.toInt() ?? 200),
                  isDeleted: Value(payload['is_deleted'] == true),
                  deletedAt: Value((payload['deleted_at'] as num?)?.toInt()),
                  deviceId: payload['device_id'] as String,
                  createdAt: (payload['created_at'] as num).toInt(),
                  updatedAt: (payload['updated_at'] as num).toInt(),
                  serverSeq: Value(serverSeq),
                ),
              );
          break;

        case 'item':
        case 'item_delete':
        case 'item_restore':
          await _upsertItemFromPayload(db, payload, serverSeq);
          break;

        case 'sale':
          final saleMap = payload['sale'] as Map<String, dynamic>;
          final itemsList = (payload['items'] as List<dynamic>?) ?? const [];
          final movementsList =
              (payload['movements'] as List<dynamic>?) ?? const [];
          await _insertSaleBundleIdempotent(
            db: db,
            saleMap: saleMap,
            itemsList: itemsList,
            movementsList: movementsList,
            serverSeq: serverSeq,
          );
          break;

        case 'sale_void':
          await _applyVoidIdempotent(
            db: db,
            saleId: payload['sale_id'] as String,
            voidedAt: (payload['voided_at'] as num).toInt(),
            voidedBy: payload['voided_by_device_id'] as String,
            movements: ((payload['movements'] as List<dynamic>?) ?? const [])
                .cast<Map<String, dynamic>>(),
            serverSeq: serverSeq,
          );
          break;

        case 'stock_movement':
          await _insertMovementIdempotent(db, payload, serverSeq);
          break;
      }

      // Advance helper's synced cursor (monotonic max)
      final current = await (db.select(db.deviceSettingsTable)
            ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
          .getSingle();
      if (serverSeq > current.lastSyncedServerSeq) {
        await (db.update(db.deviceSettingsTable)
              ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
            .write(
          DeviceSettingsTableCompanion(
            lastSyncedServerSeq: Value(serverSeq),
          ),
        );
      }
    });
  }

  /// Builds a full canonical snapshot of all synced store tables on the Main
  /// Phone for initial Helper onboarding or post-Restore fresh resync.
  static Future<Map<String, Object?>> buildFullSnapshotOnMain(
    AppDatabase db,
  ) async {
    final settings = await (db.select(db.deviceSettingsTable)
          ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
        .getSingle();
    final store = await (db.select(db.storeProfiles)
          ..where((t) => t.id.equals(AppDatabase.defaultStoreProfileId)))
        .getSingle();
    final categories = await db.select(db.categories).get();
    final items = await db.select(db.items).get();
    final sales = await db.select(db.sales).get();
    final saleItems = await db.select(db.saleItems).get();
    final movements = await db.select(db.stockMovements).get();
    final latestSeq = await getLatestServerSeq(db);

    return <String, Object?>{
      'sync_epoch_id': settings.syncEpochId,
      'latest_server_seq': latestSeq,
      'store_profile': <String, Object?>{
        'id': store.id,
        'store_name': store.storeName,
        'updated_by_device_id': store.updatedByDeviceId,
        'updated_at': store.updatedAt,
        'server_seq': store.serverSeq,
      },
      'categories': categories
          .map(
            (c) => <String, Object?>{
              'id': c.id,
              'name': c.name,
              'icon_key': c.iconKey,
              'is_built_in': c.isBuiltIn,
              'built_in_key': c.builtInKey,
              'sort_order': c.sortOrder,
              'is_deleted': c.isDeleted,
              'deleted_at': c.deletedAt,
              'device_id': c.deviceId,
              'created_at': c.createdAt,
              'updated_at': c.updatedAt,
              'server_seq': c.serverSeq,
            },
          )
          .toList(),
      'items': items.map(_itemRowToPayload).toList(),
      'sales': sales
          .map(
            (s) => <String, Object?>{
              'id': s.id,
              'sold_at': s.soldAt,
              'total_centavos': s.totalCentavos,
              'cash_received_centavos': s.cashReceivedCentavos,
              'change_centavos': s.changeCentavos,
              'is_voided': s.isVoided,
              'voided_at': s.voidedAt,
              'voided_by_device_id': s.voidedByDeviceId,
              'device_id': s.deviceId,
              'created_at': s.createdAt,
              'updated_at': s.updatedAt,
              'server_seq': s.serverSeq,
            },
          )
          .toList(),
      'sale_items': saleItems
          .map(
            (l) => <String, Object?>{
              'id': l.id,
              'sale_id': l.saleId,
              'item_id': l.itemId,
              'item_name_snapshot': l.itemNameSnapshot,
              'category_id_snapshot': l.categoryIdSnapshot,
              'unit_type': l.unitType,
              'pieces_per_unit': l.piecesPerUnit,
              'quantity': l.quantity,
              'unit_price_centavos': l.unitPriceCentavos,
              'unit_cost_centavos': l.unitCostCentavos,
              'line_total_centavos': l.lineTotalCentavos,
              'line_cost_centavos': l.lineCostCentavos,
              'device_id': l.deviceId,
              'created_at': l.createdAt,
            },
          )
          .toList(),
      'stock_movements': movements
          .map(
            (m) => <String, Object?>{
              'id': m.id,
              'item_id': m.itemId,
              'movement_type': m.movementType,
              'delta_pieces': m.deltaPieces,
              'sale_id': m.saleId,
              'sale_item_id': m.saleItemId,
              'note': m.note,
              'device_id': m.deviceId,
              'created_at': m.createdAt,
              'server_seq': m.serverSeq,
            },
          )
          .toList(),
    };
  }

  /// Replaces a Helper's synced store tables cleanly with a fresh snapshot
  /// from the Main Phone (used on first sync or after Main Phone Restore).
  ///
  /// Preserves the Helper's per-device language, display options, and keys.
  /// Returns the list of relative `photo_path`s referenced by items in the snapshot.
  static Future<List<String>> applyFullSnapshotOnHelper({
    required AppDatabase db,
    required Map<String, dynamic> snapshot,
  }) async {
    final newEpochId = snapshot['sync_epoch_id'] as String;
    final latestSeq = (snapshot['latest_server_seq'] as num).toInt();
    final store = snapshot['store_profile'] as Map<String, dynamic>;
    final categories =
        ((snapshot['categories'] as List<dynamic>?) ?? const [])
            .cast<Map<String, dynamic>>();
    final items = ((snapshot['items'] as List<dynamic>?) ?? const [])
        .cast<Map<String, dynamic>>();
    final sales = ((snapshot['sales'] as List<dynamic>?) ?? const [])
        .cast<Map<String, dynamic>>();
    final saleItems = ((snapshot['sale_items'] as List<dynamic>?) ?? const [])
        .cast<Map<String, dynamic>>();
    final movements =
        ((snapshot['stock_movements'] as List<dynamic>?) ?? const [])
            .cast<Map<String, dynamic>>();

    final photoPaths = <String>{};

    await db.transaction(() async {
      await db.delete(db.stockMovements).go();
      await db.delete(db.saleItems).go();
      await db.delete(db.sales).go();
      await db.delete(db.items).go();
      await db.delete(db.categories).go();
      await db.delete(db.storeProfiles).go();
      await db.delete(db.syncOutbox).go();

      await db.into(db.storeProfiles).insert(
            StoreProfilesCompanion.insert(
              id: store['id'] as String,
              storeName: Value((store['store_name'] as String?) ?? ''),
              updatedByDeviceId: store['updated_by_device_id'] as String,
              updatedAt: (store['updated_at'] as num).toInt(),
              serverSeq: Value((store['server_seq'] as num?)?.toInt() ?? 0),
            ),
          );

      for (final c in categories) {
        await db.into(db.categories).insert(
              CategoriesCompanion.insert(
                id: c['id'] as String,
                name: c['name'] as String,
                iconKey: c['icon_key'] as String,
                isBuiltIn: Value(c['is_built_in'] == true),
                builtInKey: Value(c['built_in_key'] as String?),
                sortOrder: Value((c['sort_order'] as num?)?.toInt() ?? 100),
                isDeleted: Value(c['is_deleted'] == true),
                deletedAt: Value((c['deleted_at'] as num?)?.toInt()),
                deviceId: c['device_id'] as String,
                createdAt: (c['created_at'] as num).toInt(),
                updatedAt: (c['updated_at'] as num).toInt(),
                serverSeq: Value((c['server_seq'] as num?)?.toInt() ?? 0),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }

      for (final item in items) {
        final photoPath = item['photo_path'] as String?;
        if (photoPath != null && photoPath.isNotEmpty) {
          photoPaths.add(photoPath);
        }
        await _upsertItemFromPayload(
          db,
          item,
          (item['server_seq'] as num?)?.toInt() ?? 0,
        );
      }

      for (final s in sales) {
        await db.into(db.sales).insert(
              SalesCompanion.insert(
                id: s['id'] as String,
                soldAt: (s['sold_at'] as num).toInt(),
                totalCentavos: (s['total_centavos'] as num).toInt(),
                cashReceivedCentavos:
                    Value((s['cash_received_centavos'] as num?)?.toInt()),
                changeCentavos:
                    Value((s['change_centavos'] as num?)?.toInt()),
                isVoided: Value(s['is_voided'] == true),
                voidedAt: Value((s['voided_at'] as num?)?.toInt()),
                voidedByDeviceId: Value(s['voided_by_device_id'] as String?),
                deviceId: s['device_id'] as String,
                createdAt: (s['created_at'] as num).toInt(),
                updatedAt: (s['updated_at'] as num).toInt(),
                serverSeq: Value((s['server_seq'] as num?)?.toInt() ?? 0),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }

      for (final l in saleItems) {
        await db.into(db.saleItems).insert(
              SaleItemsCompanion.insert(
                id: l['id'] as String,
                saleId: l['sale_id'] as String,
                itemId: l['item_id'] as String,
                itemNameSnapshot: l['item_name_snapshot'] as String,
                categoryIdSnapshot: l['category_id_snapshot'] as String,
                unitType: l['unit_type'] as String,
                piecesPerUnit: (l['pieces_per_unit'] as num).toInt(),
                quantity: (l['quantity'] as num).toInt(),
                unitPriceCentavos: (l['unit_price_centavos'] as num).toInt(),
                unitCostCentavos:
                    Value((l['unit_cost_centavos'] as num?)?.toInt()),
                lineTotalCentavos: (l['line_total_centavos'] as num).toInt(),
                lineCostCentavos:
                    Value((l['line_cost_centavos'] as num?)?.toInt()),
                deviceId: l['device_id'] as String,
                createdAt: (l['created_at'] as num).toInt(),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }

      for (final m in movements) {
        await _insertMovementIdempotent(
          db,
          m,
          (m['server_seq'] as num?)?.toInt() ?? 0,
        );
      }

      await (db.update(db.deviceSettingsTable)
            ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
          .write(
        DeviceSettingsTableCompanion(
          syncEpochId: Value(newEpochId),
          lastSyncedServerSeq: Value(latestSeq),
        ),
      );
    });

    return photoPaths.toList();
  }

  static Future<int> getLatestServerSeq(AppDatabase db) async {
    final maxExpr = db.syncEvents.serverSeq.max();
    final row = await (db.selectOnly(db.syncEvents)..addColumns([maxExpr]))
        .getSingle();
    return row.read(maxExpr) ?? 0;
  }

  static Future<List<Map<String, Object?>>> getEventsSince(
    AppDatabase db,
    int sinceSeq,
  ) async {
    final rows = await (db.select(db.syncEvents)
          ..where((t) => t.serverSeq.isBiggerThanValue(sinceSeq))
          ..orderBy([(t) => OrderingTerm.asc(t.serverSeq)]))
        .get();
    return rows.map(eventToWireMap).toList();
  }

  static Map<String, Object?> eventToWireMap(SyncEvent event) {
    return <String, Object?>{
      'server_seq': event.serverSeq,
      'event_id': event.eventId,
      'entity_type': event.entityType,
      'entity_id': event.entityId,
      'origin_device_id': event.originDeviceId,
      'created_at': event.createdAt,
      'payload': jsonDecode(event.payloadJson) as Map<String, dynamic>,
    };
  }

  // -------------------------------------------------------------------------
  // Internal helpers
  // -------------------------------------------------------------------------

  static Future<int> _appendEvent({
    required AppDatabase db,
    required String eventId,
    required String entityType,
    required String entityId,
    required Map<String, Object?> payload,
    required String originDeviceId,
    required int nowMs,
  }) {
    return db.into(db.syncEvents).insert(
          SyncEventsCompanion.insert(
            eventId: eventId,
            entityType: entityType,
            entityId: entityId,
            payloadJson: jsonEncode(payload),
            originDeviceId: originDeviceId,
            createdAt: nowMs,
          ),
        );
  }

  static Future<SyncEvent> _getEventBySeq(AppDatabase db, int seq) {
    return (db.select(db.syncEvents)..where((t) => t.serverSeq.equals(seq)))
        .getSingle();
  }

  static Map<String, Object?> _itemRowToPayload(Item row) {
    return <String, Object?>{
      'id': row.id,
      'name': row.name,
      'category_id': row.categoryId,
      'photo_path': row.photoPath,
      'photo_hash': row.photoHash,
      'selling_price_centavos': row.sellingPriceCentavos,
      'cost_price_centavos': row.costPriceCentavos,
      'has_pack_option': row.hasPackOption,
      'pieces_per_pack': row.piecesPerPack,
      'pack_selling_price_centavos': row.packSellingPriceCentavos,
      'pack_cost_price_centavos': row.packCostPriceCentavos,
      'low_stock_threshold': row.lowStockThreshold,
      'is_deleted': row.isDeleted,
      'deleted_at': row.deletedAt,
      'restored_at': row.restoredAt,
      'device_id': row.deviceId,
      'created_at': row.createdAt,
      'updated_at': row.updatedAt,
      'server_seq': row.serverSeq,
    };
  }

  static Map<String, Object?> _normalizeItemPayload({
    required String entityId,
    required Map<String, dynamic> payload,
    required Item? existing,
    required bool isDeleted,
    required int? deletedAt,
    required int? restoredAt,
    required String originDeviceId,
    required int nowMs,
  }) {
    return <String, Object?>{
      'id': entityId,
      'name': (payload['name'] as String).trim(),
      'category_id': payload['category_id'] as String,
      'photo_path': payload['photo_path'] as String?,
      'photo_hash': payload['photo_hash'] as String?,
      'selling_price_centavos':
          (payload['selling_price_centavos'] as num).toInt(),
      'cost_price_centavos': (payload['cost_price_centavos'] as num?)?.toInt(),
      'has_pack_option': payload['has_pack_option'] == true,
      'pieces_per_pack': (payload['pieces_per_pack'] as num?)?.toInt(),
      'pack_selling_price_centavos':
          (payload['pack_selling_price_centavos'] as num?)?.toInt(),
      'pack_cost_price_centavos':
          (payload['pack_cost_price_centavos'] as num?)?.toInt(),
      'low_stock_threshold':
          (payload['low_stock_threshold'] as num?)?.toInt() ?? 5,
      'is_deleted': isDeleted,
      'deleted_at': deletedAt,
      'restored_at': restoredAt,
      'device_id': originDeviceId,
      'created_at':
          existing?.createdAt ?? (payload['created_at'] as num?)?.toInt() ?? nowMs,
      'updated_at': nowMs,
    };
  }

  static Future<void> _upsertItemFromPayload(
    AppDatabase db,
    Map<String, dynamic> payload,
    int serverSeq,
  ) async {
    await db.into(db.items).insertOnConflictUpdate(
          ItemsCompanion.insert(
            id: payload['id'] as String,
            name: payload['name'] as String,
            categoryId: payload['category_id'] as String,
            photoPath: Value(payload['photo_path'] as String?),
            photoHash: Value(payload['photo_hash'] as String?),
            sellingPriceCentavos:
                (payload['selling_price_centavos'] as num).toInt(),
            costPriceCentavos:
                Value((payload['cost_price_centavos'] as num?)?.toInt()),
            hasPackOption: Value(payload['has_pack_option'] == true),
            piecesPerPack: Value((payload['pieces_per_pack'] as num?)?.toInt()),
            packSellingPriceCentavos:
                Value((payload['pack_selling_price_centavos'] as num?)?.toInt()),
            packCostPriceCentavos:
                Value((payload['pack_cost_price_centavos'] as num?)?.toInt()),
            lowStockThreshold:
                Value((payload['low_stock_threshold'] as num?)?.toInt() ?? 5),
            isDeleted: Value(payload['is_deleted'] == true),
            deletedAt: Value((payload['deleted_at'] as num?)?.toInt()),
            restoredAt: Value((payload['restored_at'] as num?)?.toInt()),
            deviceId: payload['device_id'] as String,
            createdAt: (payload['created_at'] as num).toInt(),
            updatedAt: (payload['updated_at'] as num).toInt(),
            serverSeq: Value(serverSeq),
          ),
        );
  }

  static Future<void> _insertSaleBundleIdempotent({
    required AppDatabase db,
    required Map<String, dynamic> saleMap,
    required List<dynamic> itemsList,
    required List<dynamic> movementsList,
    required int serverSeq,
  }) async {
    await db.into(db.sales).insert(
          SalesCompanion.insert(
            id: saleMap['id'] as String,
            soldAt: (saleMap['sold_at'] as num).toInt(),
            totalCentavos: (saleMap['total_centavos'] as num).toInt(),
            cashReceivedCentavos:
                Value((saleMap['cash_received_centavos'] as num?)?.toInt()),
            changeCentavos:
                Value((saleMap['change_centavos'] as num?)?.toInt()),
            isVoided: Value(saleMap['is_voided'] == true),
            voidedAt: Value((saleMap['voided_at'] as num?)?.toInt()),
            voidedByDeviceId: Value(saleMap['voided_by_device_id'] as String?),
            deviceId: saleMap['device_id'] as String,
            createdAt: (saleMap['created_at'] as num).toInt(),
            updatedAt: (saleMap['updated_at'] as num).toInt(),
            serverSeq: Value(serverSeq),
          ),
          mode: InsertMode.insertOrIgnore,
        );

    for (final raw in itemsList) {
      final l = raw as Map<String, dynamic>;
      await db.into(db.saleItems).insert(
            SaleItemsCompanion.insert(
              id: l['id'] as String,
              saleId: l['sale_id'] as String,
              itemId: l['item_id'] as String,
              itemNameSnapshot: l['item_name_snapshot'] as String,
              categoryIdSnapshot: l['category_id_snapshot'] as String,
              unitType: l['unit_type'] as String,
              piecesPerUnit: (l['pieces_per_unit'] as num).toInt(),
              quantity: (l['quantity'] as num).toInt(),
              unitPriceCentavos: (l['unit_price_centavos'] as num).toInt(),
              unitCostCentavos:
                  Value((l['unit_cost_centavos'] as num?)?.toInt()),
              lineTotalCentavos: (l['line_total_centavos'] as num).toInt(),
              lineCostCentavos:
                  Value((l['line_cost_centavos'] as num?)?.toInt()),
              deviceId: l['device_id'] as String,
              createdAt: (l['created_at'] as num).toInt(),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }

    for (final raw in movementsList) {
      await _insertMovementIdempotent(
        db,
        raw as Map<String, dynamic>,
        serverSeq,
      );
    }
  }

  static Future<void> _applyVoidIdempotent({
    required AppDatabase db,
    required String saleId,
    required int voidedAt,
    required String voidedBy,
    required List<Map<String, dynamic>> movements,
    required int serverSeq,
  }) async {
    await (db.update(db.sales)..where((t) => t.id.equals(saleId))).write(
      SalesCompanion(
        isVoided: const Value(true),
        voidedAt: Value(voidedAt),
        voidedByDeviceId: Value(voidedBy),
        updatedAt: Value(voidedAt),
        serverSeq: Value(serverSeq),
      ),
    );
    for (final m in movements) {
      await _insertMovementIdempotent(db, m, serverSeq);
    }
  }

  static Future<void> _insertMovementIdempotent(
    AppDatabase db,
    Map<String, dynamic> m,
    int serverSeq,
  ) async {
    await db.into(db.stockMovements).insert(
          StockMovementsCompanion.insert(
            id: m['id'] as String,
            itemId: m['item_id'] as String,
            movementType: m['movement_type'] as String,
            deltaPieces: (m['delta_pieces'] as num).toInt(),
            saleId: Value(m['sale_id'] as String?),
            saleItemId: Value(m['sale_item_id'] as String?),
            note: Value(m['note'] as String?),
            deviceId: m['device_id'] as String,
            createdAt: (m['created_at'] as num).toInt(),
            serverSeq: Value(serverSeq),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }
}

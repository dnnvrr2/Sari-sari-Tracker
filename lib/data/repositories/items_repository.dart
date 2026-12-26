import 'package:drift/drift.dart';

import '../../core/utils/uuid_utils.dart';
import '../db/app_database.dart';
import '../models/item_with_stock.dart';
import '../services/sync_change_recorder.dart';

class MainPhoneOnlyException implements Exception {
  const MainPhoneOnlyException(this.message);
  final String message;
  @override
  String toString() => message;
}

class ItemsRepository {
  ItemsRepository(this._db) : _recorder = SyncChangeRecorder(_db);

  final AppDatabase _db;
  final SyncChangeRecorder _recorder;

  /// Watches all active (non-deleted) items with live stock computed strictly
  /// from `COALESCE(SUM(stock_movements.delta_pieces), 0)`.
  Stream<List<ItemWithStock>> watchActiveItemsWithStock() {
    return _watchItemsWithStock(isDeleted: false);
  }

  /// Watches soft-deleted items (so the Main Phone owner can restore them).
  Stream<List<ItemWithStock>> watchDeletedItemsWithStock() {
    return _watchItemsWithStock(isDeleted: true);
  }

  Stream<List<ItemWithStock>> _watchItemsWithStock({required bool isDeleted}) {
    final stockSum = _db.stockMovements.deltaPieces.sum();
    final query = _db.select(_db.items).join([
      leftOuterJoin(
        _db.stockMovements,
        _db.stockMovements.itemId.equalsExp(_db.items.id),
      ),
      leftOuterJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.items.categoryId),
      ),
    ])
      ..where(_db.items.isDeleted.equals(isDeleted))
      ..addColumns([stockSum])
      ..groupBy([_db.items.id])
      ..orderBy([OrderingTerm.asc(_db.items.name)]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return ItemWithStock(
          item: row.readTable(_db.items),
          stockPieces: row.read(stockSum) ?? 0,
          category: row.readTableOrNull(_db.categories),
        );
      }).toList();
    });
  }

  Future<List<ItemWithStock>> getActiveItemsWithStock() async {
    return watchActiveItemsWithStock().first;
  }

  Future<ItemWithStock?> getItemWithStock(String itemId) async {
    final stockSum = _db.stockMovements.deltaPieces.sum();
    final query = _db.select(_db.items).join([
      leftOuterJoin(
        _db.stockMovements,
        _db.stockMovements.itemId.equalsExp(_db.items.id),
      ),
      leftOuterJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.items.categoryId),
      ),
    ])
      ..where(_db.items.id.equals(itemId))
      ..addColumns([stockSum])
      ..groupBy([_db.items.id]);

    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return ItemWithStock(
      item: row.readTable(_db.items),
      stockPieces: row.read(stockSum) ?? 0,
      category: row.readTableOrNull(_db.categories),
    );
  }

  /// Computes live stock for a single item directly from `stock_movements`.
  Future<int> computeStockPieces(String itemId) async {
    final stockSum = _db.stockMovements.deltaPieces.sum();
    final query = _db.selectOnly(_db.stockMovements)
      ..addColumns([stockSum])
      ..where(_db.stockMovements.itemId.equals(itemId));
    final row = await query.getSingle();
    return row.read(stockSum) ?? 0;
  }

  Future<List<StockMovement>> getStockMovementsForItem(String itemId) {
    return (_db.select(_db.stockMovements)
          ..where((t) => t.itemId.equals(itemId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  /// Creates a new item and, if [initialStockPieces] != 0, records an initial
  /// `'restock'` movement in `stock_movements`.
  Future<ItemWithStock> createItem({
    required String name,
    required String categoryId,
    required int sellingPriceCentavos,
    int? costPriceCentavos,
    String? photoPath,
    String? photoHash,
    bool hasPackOption = false,
    int? piecesPerPack,
    int? packSellingPriceCentavos,
    int? packCostPriceCentavos,
    int initialStockPieces = 0,
    int lowStockThreshold = 5,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Item name cannot be empty.');
    }
    if (sellingPriceCentavos < 0) {
      throw ArgumentError('Selling price cannot be negative.');
    }
    if (hasPackOption) {
      if (piecesPerPack == null || piecesPerPack < 2) {
        throw ArgumentError('piecesPerPack must be at least 2.');
      }
      if (packSellingPriceCentavos == null || packSellingPriceCentavos < 0) {
        throw ArgumentError('packSellingPriceCentavos must be non-negative.');
      }
    }

    final itemId = UuidUtils.newId();
    await _db.transaction(() async {
      final settings = await (_db.select(_db.deviceSettingsTable)
            ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
          .getSingle();
      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;

      final itemPayload = _itemToPayload(
        id: itemId,
        name: trimmed,
        categoryId: categoryId,
        photoPath: photoPath,
        photoHash: photoHash,
        sellingPriceCentavos: sellingPriceCentavos,
        costPriceCentavos: costPriceCentavos,
        hasPackOption: hasPackOption,
        piecesPerPack: hasPackOption ? piecesPerPack : null,
        packSellingPriceCentavos:
            hasPackOption ? packSellingPriceCentavos : null,
        packCostPriceCentavos: hasPackOption ? packCostPriceCentavos : null,
        lowStockThreshold: lowStockThreshold,
        isDeleted: false,
        deletedAt: null,
        restoredAt: null,
        deviceId: settings.deviceId,
        createdAt: nowMs,
        updatedAt: nowMs,
      );

      final itemSeq = await _recorder.recordLocalMutation(
        settings: settings,
        entityType: 'item',
        entityId: itemId,
        payload: itemPayload,
        photoPath: photoPath,
      );

      await _db.into(_db.items).insert(
            ItemsCompanion.insert(
              id: itemId,
              name: trimmed,
              categoryId: categoryId,
              photoPath: Value(photoPath),
              photoHash: Value(photoHash),
              sellingPriceCentavos: sellingPriceCentavos,
              costPriceCentavos: Value(costPriceCentavos),
              hasPackOption: Value(hasPackOption),
              piecesPerPack: Value(hasPackOption ? piecesPerPack : null),
              packSellingPriceCentavos:
                  Value(hasPackOption ? packSellingPriceCentavos : null),
              packCostPriceCentavos:
                  Value(hasPackOption ? packCostPriceCentavos : null),
              lowStockThreshold: Value(lowStockThreshold),
              deviceId: settings.deviceId,
              createdAt: nowMs,
              updatedAt: nowMs,
              serverSeq: Value(itemSeq ?? 0),
            ),
          );

      if (initialStockPieces != 0) {
        await _insertStockMovementLocked(
          settings: settings,
          itemId: itemId,
          movementType: initialStockPieces > 0 ? 'restock' : 'correction',
          deltaPieces: initialStockPieces,
          note: 'initial_stock',
          nowMs: nowMs,
        );
      }
    });

    return (await getItemWithStock(itemId))!;
  }

  /// Updates an existing item. If [targetStockPieces] is supplied and differs
  /// from the current computed stock, records a `'correction'` stock movement.
  Future<ItemWithStock> updateItem({
    required String itemId,
    required String name,
    required String categoryId,
    required int sellingPriceCentavos,
    int? costPriceCentavos,
    String? photoPath,
    String? photoHash,
    bool hasPackOption = false,
    int? piecesPerPack,
    int? packSellingPriceCentavos,
    int? packCostPriceCentavos,
    int lowStockThreshold = 5,
    int? targetStockPieces,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Item name cannot be empty.');
    }
    if (hasPackOption) {
      if (piecesPerPack == null || piecesPerPack < 2) {
        throw ArgumentError('piecesPerPack must be at least 2.');
      }
      if (packSellingPriceCentavos == null || packSellingPriceCentavos < 0) {
        throw ArgumentError('packSellingPriceCentavos must be non-negative.');
      }
    }

    await _db.transaction(() async {
      final existing = await (_db.select(_db.items)
            ..where((t) => t.id.equals(itemId)))
          .getSingle();
      final settings = await (_db.select(_db.deviceSettingsTable)
            ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
          .getSingle();
      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;

      final itemPayload = _itemToPayload(
        id: itemId,
        name: trimmed,
        categoryId: categoryId,
        photoPath: photoPath,
        photoHash: photoHash,
        sellingPriceCentavos: sellingPriceCentavos,
        costPriceCentavos: costPriceCentavos,
        hasPackOption: hasPackOption,
        piecesPerPack: hasPackOption ? piecesPerPack : null,
        packSellingPriceCentavos:
            hasPackOption ? packSellingPriceCentavos : null,
        packCostPriceCentavos: hasPackOption ? packCostPriceCentavos : null,
        lowStockThreshold: lowStockThreshold,
        isDeleted: existing.isDeleted,
        deletedAt: existing.deletedAt,
        restoredAt: existing.restoredAt,
        deviceId: settings.deviceId,
        createdAt: existing.createdAt,
        updatedAt: nowMs,
      );

      final itemSeq = await _recorder.recordLocalMutation(
        settings: settings,
        entityType: 'item',
        entityId: itemId,
        baseServerSeq: existing.serverSeq,
        payload: itemPayload,
        photoPath: photoPath,
      );

      await (_db.update(_db.items)..where((t) => t.id.equals(itemId))).write(
        ItemsCompanion(
          name: Value(trimmed),
          categoryId: Value(categoryId),
          photoPath: Value(photoPath),
          photoHash: Value(photoHash),
          sellingPriceCentavos: Value(sellingPriceCentavos),
          costPriceCentavos: Value(costPriceCentavos),
          hasPackOption: Value(hasPackOption),
          piecesPerPack: Value(hasPackOption ? piecesPerPack : null),
          packSellingPriceCentavos:
              Value(hasPackOption ? packSellingPriceCentavos : null),
          packCostPriceCentavos:
              Value(hasPackOption ? packCostPriceCentavos : null),
          lowStockThreshold: Value(lowStockThreshold),
          deviceId: Value(settings.deviceId),
          updatedAt: Value(nowMs),
          serverSeq: itemSeq != null ? Value(itemSeq) : const Value.absent(),
        ),
      );

      if (targetStockPieces != null) {
        final currentStock = await computeStockPieces(itemId);
        final delta = targetStockPieces - currentStock;
        if (delta != 0) {
          await _insertStockMovementLocked(
            settings: settings,
            itemId: itemId,
            movementType: 'correction',
            deltaPieces: delta,
            note: 'edit_item_stock',
            nowMs: nowMs,
          );
        }
      }
    });

    return (await getItemWithStock(itemId))!;
  }

  /// Adds positive stock via a `'restock'` movement (e.g. from "Add Stock").
  Future<int> addStock({
    required String itemId,
    required int addedPieces,
    String? note,
  }) async {
    if (addedPieces <= 0) {
      throw ArgumentError('Added stock must be greater than zero.');
    }

    return _db.transaction(() async {
      final settings = await (_db.select(_db.deviceSettingsTable)
            ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
          .getSingle();
      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;

      await _insertStockMovementLocked(
        settings: settings,
        itemId: itemId,
        movementType: 'restock',
        deltaPieces: addedPieces,
        note: note,
        nowMs: nowMs,
      );
      return computeStockPieces(itemId);
    });
  }

  /// Corrects stock to an exact [targetStockPieces] count by inserting a
  /// `'correction'` movement (e.g. to resolve negative stock after offline sales).
  Future<int> correctStock({
    required String itemId,
    required int targetStockPieces,
    String? note,
  }) async {
    return _db.transaction(() async {
      final settings = await (_db.select(_db.deviceSettingsTable)
            ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
          .getSingle();
      final currentStock = await computeStockPieces(itemId);
      final delta = targetStockPieces - currentStock;
      if (delta == 0) return currentStock;

      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
      await _insertStockMovementLocked(
        settings: settings,
        itemId: itemId,
        movementType: 'correction',
        deltaPieces: delta,
        note: note ?? 'manual_correction',
        nowMs: nowMs,
      );
      return computeStockPieces(itemId);
    });
  }

  /// Soft-deletes an item without erasing its past sales or stock movements.
  Future<void> softDeleteItem(String itemId) async {
    await _db.transaction(() async {
      final existing = await (_db.select(_db.items)
            ..where((t) => t.id.equals(itemId)))
          .getSingle();
      if (existing.isDeleted) return;

      final settings = await (_db.select(_db.deviceSettingsTable)
            ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
          .getSingle();
      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;

      final payload = _itemToPayload(
        id: existing.id,
        name: existing.name,
        categoryId: existing.categoryId,
        photoPath: existing.photoPath,
        photoHash: existing.photoHash,
        sellingPriceCentavos: existing.sellingPriceCentavos,
        costPriceCentavos: existing.costPriceCentavos,
        hasPackOption: existing.hasPackOption,
        piecesPerPack: existing.piecesPerPack,
        packSellingPriceCentavos: existing.packSellingPriceCentavos,
        packCostPriceCentavos: existing.packCostPriceCentavos,
        lowStockThreshold: existing.lowStockThreshold,
        isDeleted: true,
        deletedAt: nowMs,
        restoredAt: existing.restoredAt,
        deviceId: settings.deviceId,
        createdAt: existing.createdAt,
        updatedAt: nowMs,
      );

      final seq = await _recorder.recordLocalMutation(
        settings: settings,
        entityType: 'item_delete',
        entityId: existing.id,
        baseServerSeq: existing.serverSeq,
        payload: payload,
      );

      await (_db.update(_db.items)..where((t) => t.id.equals(itemId))).write(
        ItemsCompanion(
          isDeleted: const Value(true),
          deletedAt: Value(nowMs),
          deviceId: Value(settings.deviceId),
          updatedAt: Value(nowMs),
          serverSeq: seq != null ? Value(seq) : const Value.absent(),
        ),
      );
    });
  }

  /// Restores a soft-deleted item. Allowed ONLY on the Main Phone (or a
  /// standalone unconnected device). Helpers cannot restore deleted items.
  Future<void> restoreDeletedItem(String itemId) async {
    await _db.transaction(() async {
      final settings = await (_db.select(_db.deviceSettingsTable)
            ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
          .getSingle();
      if (settings.deviceRole == 'helper') {
        throw const MainPhoneOnlyException(
          'Deleted items can only be restored on the Main Phone.',
        );
      }

      final existing = await (_db.select(_db.items)
            ..where((t) => t.id.equals(itemId)))
          .getSingle();
      if (!existing.isDeleted) return;

      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
      final payload = _itemToPayload(
        id: existing.id,
        name: existing.name,
        categoryId: existing.categoryId,
        photoPath: existing.photoPath,
        photoHash: existing.photoHash,
        sellingPriceCentavos: existing.sellingPriceCentavos,
        costPriceCentavos: existing.costPriceCentavos,
        hasPackOption: existing.hasPackOption,
        piecesPerPack: existing.piecesPerPack,
        packSellingPriceCentavos: existing.packSellingPriceCentavos,
        packCostPriceCentavos: existing.packCostPriceCentavos,
        lowStockThreshold: existing.lowStockThreshold,
        isDeleted: false,
        deletedAt: null,
        restoredAt: nowMs,
        deviceId: settings.deviceId,
        createdAt: existing.createdAt,
        updatedAt: nowMs,
      );

      final seq = await _recorder.recordLocalMutation(
        settings: settings,
        entityType: 'item_restore',
        entityId: existing.id,
        baseServerSeq: existing.serverSeq,
        payload: payload,
      );

      await (_db.update(_db.items)..where((t) => t.id.equals(itemId))).write(
        ItemsCompanion(
          isDeleted: const Value(false),
          deletedAt: const Value(null),
          restoredAt: Value(nowMs),
          deviceId: Value(settings.deviceId),
          updatedAt: Value(nowMs),
          serverSeq: seq != null ? Value(seq) : const Value.absent(),
        ),
      );
    });
  }

  Future<void> _insertStockMovementLocked({
    required DeviceSettingsTableData settings,
    required String itemId,
    required String movementType,
    required int deltaPieces,
    required int nowMs,
    String? note,
  }) async {
    final movementId = UuidUtils.newId();
    final payload = <String, Object?>{
      'id': movementId,
      'item_id': itemId,
      'movement_type': movementType,
      'delta_pieces': deltaPieces,
      'sale_id': null,
      'sale_item_id': null,
      'note': note,
      'device_id': settings.deviceId,
      'created_at': nowMs,
    };

    final seq = await _recorder.recordLocalMutation(
      settings: settings,
      entityType: 'stock_movement',
      entityId: movementId,
      payload: payload,
    );

    await _db.into(_db.stockMovements).insert(
          StockMovementsCompanion.insert(
            id: movementId,
            itemId: itemId,
            movementType: movementType,
            deltaPieces: deltaPieces,
            note: Value(note),
            deviceId: settings.deviceId,
            createdAt: nowMs,
            serverSeq: Value(seq ?? 0),
          ),
        );
  }

  Map<String, Object?> _itemToPayload({
    required String id,
    required String name,
    required String categoryId,
    required String? photoPath,
    required String? photoHash,
    required int sellingPriceCentavos,
    required int? costPriceCentavos,
    required bool hasPackOption,
    required int? piecesPerPack,
    required int? packSellingPriceCentavos,
    required int? packCostPriceCentavos,
    required int lowStockThreshold,
    required bool isDeleted,
    required int? deletedAt,
    required int? restoredAt,
    required String deviceId,
    required int createdAt,
    required int updatedAt,
  }) {
    return <String, Object?>{
      'id': id,
      'name': name,
      'category_id': categoryId,
      'photo_path': photoPath,
      'photo_hash': photoHash,
      'selling_price_centavos': sellingPriceCentavos,
      'cost_price_centavos': costPriceCentavos,
      'has_pack_option': hasPackOption,
      'pieces_per_pack': piecesPerPack,
      'pack_selling_price_centavos': packSellingPriceCentavos,
      'pack_cost_price_centavos': packCostPriceCentavos,
      'low_stock_threshold': lowStockThreshold,
      'is_deleted': isDeleted,
      'deleted_at': deletedAt,
      'restored_at': restoredAt,
      'device_id': deviceId,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

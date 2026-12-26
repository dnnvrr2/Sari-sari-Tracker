import 'package:drift/drift.dart';

import '../../core/utils/uuid_utils.dart';
import '../db/app_database.dart';
import '../models/sale_models.dart';
import '../services/sync_change_recorder.dart';

class SalesRepository {
  SalesRepository(this._db) : _recorder = SyncChangeRecorder(_db);

  final AppDatabase _db;
  final SyncChangeRecorder _recorder;

  /// Records a sale atomically: inserts `sales`, `sale_items` (with historical
  /// price/cost/pack-size snapshots), and negative `'sale'` rows in
  /// `stock_movements`.
  ///
  /// Works even if stock drops below zero or if an item was soft-deleted on
  /// another device so no real-world sale is ever lost.
  Future<SaleWithItems> recordSale({
    required List<SaleLineInput> lines,
    int? cashReceivedCentavos,
    DateTime? soldAt,
  }) async {
    if (lines.isEmpty) {
      throw ArgumentError('Cannot record a sale with no items.');
    }

    final saleId = UuidUtils.newId();
    await _db.transaction(() async {
      final settings = await (_db.select(_db.deviceSettingsTable)
            ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
          .getSingle();
      final nowMs = (soldAt ?? DateTime.now()).toUtc().millisecondsSinceEpoch;

      final builtLines = <SaleItemsCompanion>[];
      final builtMovements = <StockMovementsCompanion>[];
      final linesJson = <Map<String, Object?>>[];
      final movementsJson = <Map<String, Object?>>[];
      var totalCentavos = 0;

      for (final line in lines) {
        if (line.quantity <= 0) {
          throw ArgumentError('Quantity must be greater than zero.');
        }
        final item = await (_db.select(_db.items)
              ..where((t) => t.id.equals(line.itemId)))
            .getSingle();

        final isPack = line.unitType == SaleUnitType.pack;
        if (isPack &&
            (!item.hasPackOption ||
                item.piecesPerPack == null ||
                item.packSellingPriceCentavos == null)) {
          throw StateError('Item "${item.name}" does not support pack sales.');
        }

        final piecesPerUnit = isPack ? item.piecesPerPack! : 1;
        final unitPrice =
            isPack ? item.packSellingPriceCentavos! : item.sellingPriceCentavos;
        final int? unitCost;
        if (isPack) {
          unitCost = item.packCostPriceCentavos ??
              (item.costPriceCentavos != null
                  ? item.costPriceCentavos! * piecesPerUnit
                  : null);
        } else {
          unitCost = item.costPriceCentavos;
        }

        final lineTotal = unitPrice * line.quantity;
        final lineCost = unitCost != null ? unitCost * line.quantity : null;
        totalCentavos += lineTotal;

        final saleItemId = UuidUtils.newId();
        final movementId = UuidUtils.saleMovementId(saleItemId);
        final deltaPieces = -(line.quantity * piecesPerUnit);

        builtLines.add(
          SaleItemsCompanion.insert(
            id: saleItemId,
            saleId: saleId,
            itemId: item.id,
            itemNameSnapshot: item.name,
            categoryIdSnapshot: item.categoryId,
            unitType: line.unitType.dbValue,
            piecesPerUnit: piecesPerUnit,
            quantity: line.quantity,
            unitPriceCentavos: unitPrice,
            unitCostCentavos: Value(unitCost),
            lineTotalCentavos: lineTotal,
            lineCostCentavos: Value(lineCost),
            deviceId: settings.deviceId,
            createdAt: nowMs,
          ),
        );

        linesJson.add(<String, Object?>{
          'id': saleItemId,
          'sale_id': saleId,
          'item_id': item.id,
          'item_name_snapshot': item.name,
          'category_id_snapshot': item.categoryId,
          'unit_type': line.unitType.dbValue,
          'pieces_per_unit': piecesPerUnit,
          'quantity': line.quantity,
          'unit_price_centavos': unitPrice,
          'unit_cost_centavos': unitCost,
          'line_total_centavos': lineTotal,
          'line_cost_centavos': lineCost,
          'device_id': settings.deviceId,
          'created_at': nowMs,
        });

        builtMovements.add(
          StockMovementsCompanion.insert(
            id: movementId,
            itemId: item.id,
            movementType: 'sale',
            deltaPieces: deltaPieces,
            saleId: Value(saleId),
            saleItemId: Value(saleItemId),
            deviceId: settings.deviceId,
            createdAt: nowMs,
          ),
        );

        movementsJson.add(<String, Object?>{
          'id': movementId,
          'item_id': item.id,
          'movement_type': 'sale',
          'delta_pieces': deltaPieces,
          'sale_id': saleId,
          'sale_item_id': saleItemId,
          'note': null,
          'device_id': settings.deviceId,
          'created_at': nowMs,
        });
      }

      final int? changeCentavos = cashReceivedCentavos != null
          ? cashReceivedCentavos - totalCentavos
          : null;

      final payload = <String, Object?>{
        'sale': <String, Object?>{
          'id': saleId,
          'sold_at': nowMs,
          'total_centavos': totalCentavos,
          'cash_received_centavos': cashReceivedCentavos,
          'change_centavos': changeCentavos,
          'is_voided': false,
          'voided_at': null,
          'voided_by_device_id': null,
          'device_id': settings.deviceId,
          'created_at': nowMs,
          'updated_at': nowMs,
        },
        'items': linesJson,
        'movements': movementsJson,
      };

      final seq = await _recorder.recordLocalMutation(
        settings: settings,
        entityType: 'sale',
        entityId: saleId,
        payload: payload,
      );

      await _db.into(_db.sales).insert(
            SalesCompanion.insert(
              id: saleId,
              soldAt: nowMs,
              totalCentavos: totalCentavos,
              cashReceivedCentavos: Value(cashReceivedCentavos),
              changeCentavos: Value(changeCentavos),
              deviceId: settings.deviceId,
              createdAt: nowMs,
              updatedAt: nowMs,
              serverSeq: Value(seq ?? 0),
            ),
            mode: InsertMode.insertOrIgnore,
          );

      for (final lineCompanion in builtLines) {
        await _db.into(_db.saleItems).insert(
              lineCompanion,
              mode: InsertMode.insertOrIgnore,
            );
      }
      for (final mov in builtMovements) {
        await _db.into(_db.stockMovements).insert(
              mov.copyWith(serverSeq: Value(seq ?? 0)),
              mode: InsertMode.insertOrIgnore,
            );
      }
    });

    return (await getSaleWithItems(saleId))!;
  }

  /// Voids a sale idempotently and adds positive `'void'` stock movements
  /// restoring the exact historical piece counts. Calling this more than once
  /// on the same sale is a safe no-op.
  Future<void> voidSale(String saleId) async {
    await _db.transaction(() async {
      final sale = await (_db.select(_db.sales)
            ..where((t) => t.id.equals(saleId)))
          .getSingleOrNull();
      if (sale == null || sale.isVoided) return;

      final settings = await (_db.select(_db.deviceSettingsTable)
            ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
          .getSingle();
      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
      final lines = await (_db.select(_db.saleItems)
            ..where((t) => t.saleId.equals(saleId)))
          .get();

      final movementsJson = <Map<String, Object?>>[];
      for (final line in lines) {
        final voidMovementId = UuidUtils.voidMovementId(line.id);
        final restoredPieces = line.quantity * line.piecesPerUnit;
        movementsJson.add(<String, Object?>{
          'id': voidMovementId,
          'item_id': line.itemId,
          'movement_type': 'void',
          'delta_pieces': restoredPieces,
          'sale_id': saleId,
          'sale_item_id': line.id,
          'note': 'void_sale',
          'device_id': settings.deviceId,
          'created_at': nowMs,
        });
      }

      final payload = <String, Object?>{
        'sale_id': saleId,
        'voided_at': nowMs,
        'voided_by_device_id': settings.deviceId,
        'movements': movementsJson,
      };

      final seq = await _recorder.recordLocalMutation(
        settings: settings,
        entityType: 'sale_void',
        entityId: saleId,
        baseServerSeq: sale.serverSeq,
        payload: payload,
      );

      await (_db.update(_db.sales)..where((t) => t.id.equals(saleId))).write(
        SalesCompanion(
          isVoided: const Value(true),
          voidedAt: Value(nowMs),
          voidedByDeviceId: Value(settings.deviceId),
          updatedAt: Value(nowMs),
          serverSeq: seq != null ? Value(seq) : const Value.absent(),
        ),
      );

      for (final line in lines) {
        final voidMovementId = UuidUtils.voidMovementId(line.id);
        final restoredPieces = line.quantity * line.piecesPerUnit;
        await _db.into(_db.stockMovements).insert(
              StockMovementsCompanion.insert(
                id: voidMovementId,
                itemId: line.itemId,
                movementType: 'void',
                deltaPieces: restoredPieces,
                saleId: Value(saleId),
                saleItemId: Value(line.id),
                note: const Value('void_sale'),
                deviceId: settings.deviceId,
                createdAt: nowMs,
                serverSeq: Value(seq ?? 0),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
    });
  }

  Future<SaleWithItems?> getSaleWithItems(String saleId) async {
    final sale = await (_db.select(_db.sales)
          ..where((t) => t.id.equals(saleId)))
        .getSingleOrNull();
    if (sale == null) return null;
    final lines = await (_db.select(_db.saleItems)
          ..where((t) => t.saleId.equals(saleId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
    return SaleWithItems(sale: sale, items: lines);
  }

  /// Watches sales in `[startInclusive, endExclusive)` ordered newest first.
  Stream<List<SaleWithItems>> watchSalesInRange({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) {
    final startMs = startInclusive.toUtc().millisecondsSinceEpoch;
    final endMs = endExclusive.toUtc().millisecondsSinceEpoch;

    final salesStream = (_db.select(_db.sales)
          ..where(
            (t) =>
                t.soldAt.isBiggerOrEqualValue(startMs) &
                t.soldAt.isSmallerThanValue(endMs),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.soldAt)]))
        .watch();

    return salesStream.asyncMap((salesList) async {
      if (salesList.isEmpty) return const <SaleWithItems>[];
      final saleIds = salesList.map((s) => s.id).toList();
      final allLines = await (_db.select(_db.saleItems)
            ..where((t) => t.saleId.isIn(saleIds)))
          .get();
      final linesBySale = <String, List<SaleItem>>{};
      for (final line in allLines) {
        (linesBySale[line.saleId] ??= <SaleItem>[]).add(line);
      }
      return salesList
          .map(
            (sale) => SaleWithItems(
              sale: sale,
              items: linesBySale[sale.id] ?? const <SaleItem>[],
            ),
          )
          .toList();
    });
  }
}

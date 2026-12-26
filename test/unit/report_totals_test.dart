import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_sari_tracker/core/utils/uuid_utils.dart';
import 'package:sari_sari_tracker/data/db/app_database.dart';
import 'package:sari_sari_tracker/data/models/sale_models.dart';
import 'package:sari_sari_tracker/data/repositories/items_repository.dart';
import 'package:sari_sari_tracker/data/repositories/sales_repository.dart';
import 'package:sari_sari_tracker/data/services/csv_export_service.dart';
import 'package:sari_sari_tracker/state/report_provider.dart';

void main() {
  late AppDatabase db;
  late ItemsRepository itemsRepo;
  late SalesRepository salesRepo;

  setUp(() async {
    db = AppDatabase.inMemory();
    await db.ensureInitialized();
    itemsRepo = ItemsRepository(db);
    salesRepo = SalesRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test(
      'report totals match active sales, profit counts only costed items, and historical prices survive edits and deletes',
      () async {
    final now = DateTime(2026, 12, 23, 14, 0);

    // Item A HAS cost price (₱20 sell, ₱15 cost -> ₱5 profit/pc)
    final itemA = await itemsRepo.createItem(
      name: 'Sardinas',
      categoryId: UuidUtils.builtInCategoryId('canned_goods'),
      sellingPriceCentavos: 2000,
      costPriceCentavos: 1500,
      initialStockPieces: 30,
    );

    // Item B has NO cost price (₱10 sell, cost null)
    final itemB = await itemsRepo.createItem(
      name: 'Candy, "Mint"',
      categoryId: UuidUtils.builtInCategoryId('snacks'),
      sellingPriceCentavos: 1000,
      initialStockPieces: 20,
    );

    // Sale 1: 3x Item A (₱60, cost ₱45, profit ₱15) + 2x Item B (₱20, no cost) = ₱80
    final sale1 = await salesRepo.recordSale(
      soldAt: now,
      lines: [
        SaleLineInput(
          itemId: itemA.id,
          unitType: SaleUnitType.piece,
          quantity: 3,
        ),
        SaleLineInput(
          itemId: itemB.id,
          unitType: SaleUnitType.piece,
          quantity: 2,
        ),
      ],
    );

    // Sale 2 (will be voided): 5x Item A (₱100)
    final sale2 = await salesRepo.recordSale(
      soldAt: now.add(const Duration(minutes: 10)),
      lines: [
        SaleLineInput(
          itemId: itemA.id,
          unitType: SaleUnitType.piece,
          quantity: 5,
        ),
      ],
    );
    await salesRepo.voidSale(sale2.sale.id);

    // Edit Item A price later (₱20 -> ₱35) AND soft-delete Item B
    await itemsRepo.updateItem(
      itemId: itemA.id,
      name: 'Sardinas Deluxe',
      categoryId: UuidUtils.builtInCategoryId('canned_goods'),
      sellingPriceCentavos: 3500,
      costPriceCentavos: 2500,
    );
    await itemsRepo.softDeleteItem(itemB.id);

    final (start, end) = resolveReportDateRange(
      period: ReportPeriod.today,
      now: now,
    );
    final salesInRange = await salesRepo
        .watchSalesInRange(startInclusive: start, endExclusive: end)
        .first;
    final activeItems = await itemsRepo.getActiveItemsWithStock();

    final summary = computeReportSummary(
      salesInRange: salesInRange,
      activeItems: activeItems,
    );

    // Sale 2 is voided so totals reflect ONLY Sale 1 at its HISTORICAL prices!
    expect(summary.activeSaleCount, 1);
    expect(summary.totalSalesCentavos, 8000); // ₱80.00 (not updated to ₱35)
    expect(summary.totalUnitsSold, 5); // 3 + 2
    expect(summary.costedUnitsSold, 3); // only Item A had a cost price
    expect(summary.estimatedProfitCentavos, 1500); // 3 * (₱20 - ₱15) = ₱15.00
    expect(summary.salesHistory.length, 2); // includes voided sale in history
    expect(summary.bestSellers.first.itemName, 'Sardinas');
    expect(summary.bestSellers.first.totalRevenueCentavos, 6000);

    // Historical line item in Sale 1 still shows old name and old price
    final reloadedSale1 = await salesRepo.getSaleWithItems(sale1.sale.id);
    expect(reloadedSale1!.items.first.itemNameSnapshot, 'Sardinas');
    expect(reloadedSale1.items.first.unitPriceCentavos, 2000);

    // CSV export includes UTF-8 BOM, escapes commas/quotes, and excludes profit on voided/uncosted rows
    const csvService = CsvExportService();
    final csv = csvService.buildSalesCsv(salesInRange);
    expect(csv.startsWith(CsvExportService.utf8Bom), isTrue);
    expect(csv, contains('"Candy, ""Mint"""'));
    expect(csv, contains('VOIDED'));
    expect(csv, contains('COMPLETED'));
    expect(csv, contains('15.00'));
  });

  test('resolves Today, This Week, This Month, and Custom date boundaries accurately',
      () {
    // Wednesday Dec 23, 2026
    final wednesday = DateTime(2026, 12, 23, 15, 30);

    final (tStart, tEnd) = resolveReportDateRange(
      period: ReportPeriod.today,
      now: wednesday,
    );
    expect(tStart, DateTime(2026, 12, 23));
    expect(tEnd, DateTime(2026, 12, 24));

    final (wStart, wEnd) = resolveReportDateRange(
      period: ReportPeriod.thisWeek,
      now: wednesday,
    );
    expect(wStart, DateTime(2026, 12, 21)); // Monday
    expect(wEnd, DateTime(2026, 12, 28)); // Next Monday

    final (mStart, mEnd) = resolveReportDateRange(
      period: ReportPeriod.thisMonth,
      now: wednesday,
    );
    expect(mStart, DateTime(2026, 12, 1));
    expect(mEnd, DateTime(2027, 1, 1));

    final (cStart, cEnd) = resolveReportDateRange(
      period: ReportPeriod.custom,
      now: wednesday,
      customRange: DateTimeRange(
        start: DateTime(2026, 12, 10),
        end: DateTime(2026, 12, 12),
      ),
    );
    expect(cStart, DateTime(2026, 12, 10));
    expect(cEnd, DateTime(2026, 12, 13));
  });
}

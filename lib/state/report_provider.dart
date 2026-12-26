import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/item_with_stock.dart';
import '../data/models/sale_models.dart';
import '../data/services/csv_export_service.dart';
import 'app_providers.dart';

enum ReportPeriod { today, thisWeek, thisMonth, custom }

class BestSellerEntry {
  const BestSellerEntry({
    required this.itemId,
    required this.itemName,
    required this.totalUnitsSold,
    required this.totalPiecesSold,
    required this.totalRevenueCentavos,
  });

  final String itemId;
  final String itemName;
  final int totalUnitsSold;
  final int totalPiecesSold;
  final int totalRevenueCentavos;
}

class ReportSummary {
  const ReportSummary({
    required this.totalSalesCentavos,
    required this.activeSaleCount,
    required this.totalUnitsSold,
    required this.totalPiecesSold,
    required this.estimatedProfitCentavos,
    required this.costedUnitsSold,
    required this.bestSellers,
    required this.lowStockItems,
    required this.salesHistory,
  });

  final int totalSalesCentavos;
  final int activeSaleCount;
  final int totalUnitsSold;
  final int totalPiecesSold;

  /// Sum of `(lineTotal - lineCost)` ONLY for active sale lines that have a
  /// recorded cost price. `null` if no sold items in this period had a cost.
  final int? estimatedProfitCentavos;

  /// Number of sold units (out of [totalUnitsSold]) that had a cost price.
  final int costedUnitsSold;

  final List<BestSellerEntry> bestSellers;
  final List<ItemWithStock> lowStockItems;
  final List<SaleWithItems> salesHistory;
}

/// Computes local date boundaries `[startInclusive, endExclusive)` for a period.
(DateTime, DateTime) resolveReportDateRange({
  required ReportPeriod period,
  required DateTime now,
  DateTimeRange? customRange,
}) {
  final localNow = now.toLocal();
  final todayStart = DateTime(localNow.year, localNow.month, localNow.day);

  switch (period) {
    case ReportPeriod.today:
      return (todayStart, todayStart.add(const Duration(days: 1)));
    case ReportPeriod.thisWeek:
      // Monday = 1 .. Sunday = 7
      final daysFromMonday = localNow.weekday - DateTime.monday;
      final weekStart = todayStart.subtract(Duration(days: daysFromMonday));
      return (weekStart, weekStart.add(const Duration(days: 7)));
    case ReportPeriod.thisMonth:
      final monthStart = DateTime(localNow.year, localNow.month, 1);
      final nextMonthStart = (localNow.month == 12)
          ? DateTime(localNow.year + 1, 1, 1)
          : DateTime(localNow.year, localNow.month + 1, 1);
      return (monthStart, nextMonthStart);
    case ReportPeriod.custom:
      if (customRange == null) {
        return (todayStart, todayStart.add(const Duration(days: 1)));
      }
      final start = DateTime(
        customRange.start.year,
        customRange.start.month,
        customRange.start.day,
      );
      final endExclusive = DateTime(
        customRange.end.year,
        customRange.end.month,
        customRange.end.day,
      ).add(const Duration(days: 1));
      return (start, endExclusive);
  }
}

/// Pure aggregation engine for the Report screen.
///
/// - Excludes voided sales from totals, items sold, profit, and best sellers.
/// - Computes estimated profit ONLY from lines with a recorded cost price.
/// - Uses historical snapshots so price edits or deleted items never corrupt past reports.
ReportSummary computeReportSummary({
  required List<SaleWithItems> salesInRange,
  required List<ItemWithStock> activeItems,
}) {
  var totalSalesCentavos = 0;
  var activeSaleCount = 0;
  var totalUnitsSold = 0;
  var totalPiecesSold = 0;
  var profitSum = 0;
  var costedUnitsSold = 0;

  final bestMap = <String, _BestAccumulator>{};

  for (final entry in salesInRange) {
    if (entry.sale.isVoided) continue;
    activeSaleCount++;
    totalSalesCentavos += entry.sale.totalCentavos;

    for (final line in entry.items) {
      totalUnitsSold += line.quantity;
      final pieces = line.quantity * line.piecesPerUnit;
      totalPiecesSold += pieces;

      if (line.lineCostCentavos != null) {
        profitSum += line.lineTotalCentavos - line.lineCostCentavos!;
        costedUnitsSold += line.quantity;
      }

      final acc = bestMap.putIfAbsent(
        line.itemId,
        () => _BestAccumulator(
          itemId: line.itemId,
          itemName: line.itemNameSnapshot,
        ),
      );
      acc.units += line.quantity;
      acc.pieces += pieces;
      acc.revenue += line.lineTotalCentavos;
    }
  }

  final bestSellers = bestMap.values
      .map(
        (acc) => BestSellerEntry(
          itemId: acc.itemId,
          itemName: acc.itemName,
          totalUnitsSold: acc.units,
          totalPiecesSold: acc.pieces,
          totalRevenueCentavos: acc.revenue,
        ),
      )
      .toList()
    ..sort((a, b) {
      final revCmp = b.totalRevenueCentavos.compareTo(a.totalRevenueCentavos);
      if (revCmp != 0) return revCmp;
      return b.totalUnitsSold.compareTo(a.totalUnitsSold);
    });

  // Low-stock & negative-stock active items, ordered most urgent (lowest stock) first
  final lowStockItems = activeItems
      .where((item) => item.isLowStock || item.isOutOfStock)
      .toList()
    ..sort((a, b) {
      final stockCmp = a.stockPieces.compareTo(b.stockPieces);
      if (stockCmp != 0) return stockCmp;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

  return ReportSummary(
    totalSalesCentavos: totalSalesCentavos,
    activeSaleCount: activeSaleCount,
    totalUnitsSold: totalUnitsSold,
    totalPiecesSold: totalPiecesSold,
    estimatedProfitCentavos: costedUnitsSold > 0 ? profitSum : null,
    costedUnitsSold: costedUnitsSold,
    bestSellers: bestSellers,
    lowStockItems: lowStockItems,
    salesHistory: salesInRange,
  );
}

class _BestAccumulator {
  _BestAccumulator({required this.itemId, required this.itemName});

  final String itemId;
  final String itemName;
  int units = 0;
  int pieces = 0;
  int revenue = 0;
}

final csvExportServiceProvider = Provider<CsvExportService>(
  (ref) => const CsvExportService(),
);

final reportPeriodProvider = StateProvider<ReportPeriod>(
  (ref) => ReportPeriod.today,
);

final reportCustomRangeProvider = StateProvider<DateTimeRange?>((ref) => null);

/// Clock provider so tests can control "now" cleanly if desired.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final reportSalesInRangeProvider = StreamProvider<List<SaleWithItems>>((ref) {
  final period = ref.watch(reportPeriodProvider);
  final customRange = ref.watch(reportCustomRangeProvider);
  final now = ref.watch(clockProvider)();
  final (start, end) = resolveReportDateRange(
    period: period,
    now: now,
    customRange: customRange,
  );
  return ref.watch(salesRepositoryProvider).watchSalesInRange(
        startInclusive: start,
        endExclusive: end,
      );
});

final reportSummaryProvider = Provider<AsyncValue<ReportSummary>>((ref) {
  final salesAsync = ref.watch(reportSalesInRangeProvider);
  final itemsAsync = ref.watch(activeItemsProvider);

  return salesAsync.when(
    loading: () => const AsyncValue.loading(),
    error: AsyncValue.error,
    data: (sales) {
      final items = itemsAsync.valueOrNull ?? const <ItemWithStock>[];
      return AsyncValue.data(
        computeReportSummary(salesInRange: sales, activeItems: items),
      );
    },
  );
});

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/models/item_with_stock.dart';
import '../../data/models/sale_models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_providers.dart';
import '../../state/report_provider.dart';
import '../items/add_stock_dialog.dart';
import 'sale_detail_dialog.dart';

/// Screen 3: Report ("Report")
///
/// Shows Today, This Week, This Month, and Custom Date ranges; Total Sales,
/// Items Sold, Estimated Profit (explicitly costed items only), Best Sellers,
/// Low-Stock & Negative-Stock list, Sales History with Void confirmation, and
/// CSV Export.
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  bool _exporting = false;

  Future<void> _pickCustomDateRange() async {
    final now = ref.read(clockProvider)();
    final existing = ref.read(reportCustomRangeProvider);
    final initialRange = existing ??
        DateTimeRange(
          start: DateTime(now.year, now.month, now.day)
              .subtract(const Duration(days: 6)),
          end: DateTime(now.year, now.month, now.day),
        );

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 2),
      initialDateRange: initialRange,
    );
    if (picked == null || !mounted) return;
    ref.read(reportCustomRangeProvider.notifier).state = picked;
    ref.read(reportPeriodProvider.notifier).state = ReportPeriod.custom;
  }

  Future<void> _exportCsv(List<SaleWithItems> sales) async {
    if (_exporting) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);

    if (sales.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.reportCsvEmpty)));
      return;
    }

    setState(() => _exporting = true);
    try {
      final service = ref.read(csvExportServiceProvider);
      final csv = service.buildSalesCsv(sales);
      final now = ref.read(clockProvider)();
      final fileName = 'sari_sari_sales_${AppDateFormat.fileTimestamp(now)}.csv';
      final savedPath = await service.saveCsvFile(
        csvContent: csv,
        suggestedFileName: fileName,
      );
      if (savedPath != null && mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.reportCsvSaved(savedPath))),
        );
      }
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _confirmVoidSale(SaleWithItems saleEntry) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.reportVoidConfirmTitle,
      body: l10n.reportVoidConfirmBody,
      confirmLabel: l10n.reportVoidSale,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    await ref.read(salesRepositoryProvider).voidSale(saleEntry.sale.id);
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.reportSaleVoidedMessage)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final period = ref.watch(reportPeriodProvider);
    final customRange = ref.watch(reportCustomRangeProvider);
    final summaryAsync = ref.watch(reportSummaryProvider);
    final currentSales =
        summaryAsync.valueOrNull?.salesHistory ?? const <SaleWithItems>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.reportTitle),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Period selector + CSV export toolbar
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          key: const ValueKey('report_period_today'),
                          label: Text(l10n.reportToday),
                          selected: period == ReportPeriod.today,
                          onSelected: (_) => ref
                              .read(reportPeriodProvider.notifier)
                              .state = ReportPeriod.today,
                        ),
                        ChoiceChip(
                          key: const ValueKey('report_period_week'),
                          label: Text(l10n.reportThisWeek),
                          selected: period == ReportPeriod.thisWeek,
                          onSelected: (_) => ref
                              .read(reportPeriodProvider.notifier)
                              .state = ReportPeriod.thisWeek,
                        ),
                        ChoiceChip(
                          key: const ValueKey('report_period_month'),
                          label: Text(l10n.reportThisMonth),
                          selected: period == ReportPeriod.thisMonth,
                          onSelected: (_) => ref
                              .read(reportPeriodProvider.notifier)
                              .state = ReportPeriod.thisMonth,
                        ),
                        ChoiceChip(
                          key: const ValueKey('report_period_custom'),
                          avatar: const Icon(
                            PhosphorIconsRegular.calendarBlank,
                            size: 16,
                          ),
                          label: Text(l10n.reportCustomDates),
                          selected: period == ReportPeriod.custom,
                          onSelected: (_) => _pickCustomDateRange(),
                        ),
                      ],
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('report_export_csv_btn'),
                      onPressed:
                          _exporting ? null : () => _exportCsv(currentSales),
                      icon: const Icon(
                        PhosphorIconsRegular.downloadSimple,
                        size: 20,
                      ),
                      label: Text(l10n.reportExportCsv),
                    ),
                  ],
                ),
                if (period == ReportPeriod.custom && customRange != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${AppDateFormat.date(customRange.start)} – ${AppDateFormat.date(customRange.end)}',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1),

          // Scrollable report body
          Expanded(
            child: summaryAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (error, stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.errorGeneric),
                ),
              ),
              data: (summary) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: ListView(
                      padding: const EdgeInsets.all(14),
                      children: [
                        // 1. Summary Metric Cards
                        _MetricsGrid(summary: summary),
                        const SizedBox(height: 16),

                        // 2. Best Sellers & Low Stock (side-by-side on wide screens)
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final bestSellersCard = _BestSellersSection(
                              bestSellers: summary.bestSellers,
                            );
                            final lowStockCard = _LowStockSection(
                              lowStockItems: summary.lowStockItems,
                            );
                            if (constraints.maxWidth >= 780) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: bestSellersCard),
                                  const SizedBox(width: 14),
                                  Expanded(child: lowStockCard),
                                ],
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                bestSellersCard,
                                const SizedBox(height: 14),
                                lowStockCard,
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 16),

                        // 3. Sales History
                        _SalesHistorySection(
                          salesHistory: summary.salesHistory,
                          onInspectSale: (entry) async {
                            final voided = await showSaleDetailDialog(
                              context: context,
                              saleWithItems: entry,
                            );
                            if (voided && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.reportSaleVoidedMessage),
                                ),
                              );
                            }
                          },
                          onVoidSale: _confirmVoidSale,
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({required this.summary});

  final ReportSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final profitValue = summary.estimatedProfitCentavos != null
        ? Money.format(summary.estimatedProfitCentavos!)
        : '—';
    final profitNote = summary.costedUnitsSold > 0
        ? l10n.reportProfitNote(
            summary.costedUnitsSold,
            summary.totalUnitsSold,
          )
        : l10n.reportProfitNone;

    final cards = [
      _MetricCard(
        key: const ValueKey('metric_total_sales'),
        icon: PhosphorIconsRegular.currencyDollarSimple,
        label: l10n.reportTotalSales,
        value: Money.format(summary.totalSalesCentavos),
        highlight: true,
      ),
      _MetricCard(
        key: const ValueKey('metric_items_sold'),
        icon: PhosphorIconsRegular.shoppingBag,
        label: l10n.reportItemsSold,
        value: '${summary.totalUnitsSold}',
      ),
      _MetricCard(
        key: const ValueKey('metric_estimated_profit'),
        icon: PhosphorIconsRegular.trendUp,
        label: l10n.reportEstimatedProfit,
        value: profitValue,
        footnote: profitNote,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 740) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 12),
              Expanded(child: cards[1]),
              const SizedBox(width: 12),
              Expanded(child: cards[2]),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            cards[0],
            const SizedBox(height: 10),
            cards[1],
            const SizedBox(height: 10),
            cards[2],
          ],
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.footnote,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? footnote;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlight ? AppColors.primaryTint : AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        border: Border.all(
          color: highlight ? AppColors.primary : AppColors.border,
          width: highlight ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: highlight ? AppColors.primaryDark : AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(
                    color: highlight
                        ? AppColors.primaryDark
                        : AppColors.textSecondary,
                  ),
                  softWrap: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: textTheme.headlineMedium?.copyWith(
              color: highlight ? AppColors.primaryDark : AppColors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (footnote != null) ...[
            const SizedBox(height: 6),
            Text(
              footnote!,
              style: textTheme.bodySmall,
              softWrap: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
    this.iconColor = AppColors.primary,
  });

  final IconData icon;
  final String title;
  final Widget child;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 22, color: iconColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title, style: textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _BestSellersSection extends StatelessWidget {
  const _BestSellersSection({required this.bestSellers});

  final List<BestSellerEntry> bestSellers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    return _SectionCard(
      icon: PhosphorIconsRegular.trophy,
      title: l10n.reportBestSellers,
      child: bestSellers.isEmpty
          ? Text(
              l10n.reportNoBestSellers,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List.generate(
                bestSellers.length > 10 ? 10 : bestSellers.length,
                (index) {
                  final entry = bestSellers[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            '${index + 1}',
                            style: textTheme.labelMedium,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.itemName,
                                style: textTheme.titleSmall,
                                softWrap: true,
                              ),
                              Text(
                                l10n.reportSoldSummary(
                                  entry.totalUnitsSold,
                                  Money.format(entry.totalRevenueCentavos),
                                ),
                                style: textTheme.bodySmall?.copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                                softWrap: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _LowStockSection extends StatelessWidget {
  const _LowStockSection({required this.lowStockItems});

  final List<ItemWithStock> lowStockItems;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    return _SectionCard(
      icon: PhosphorIconsRegular.warningCircle,
      iconColor: lowStockItems.isEmpty ? AppColors.primary : AppColors.danger,
      title: l10n.reportLowStock,
      child: lowStockItems.isEmpty
          ? Text(
              l10n.reportAllStockHealthy,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: lowStockItems.map((entry) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.dangerTint,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.dangerBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.name,
                        style: textTheme.titleSmall,
                        softWrap: true,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        entry.isNegativeStock
                            ? l10n.itemsNegativeStockWarning(entry.stockPieces)
                            : entry.stockPieces == 0
                                ? l10n.itemsOutOfStock
                                : '${l10n.itemsLowStock} · ${l10n.itemsStockLeft(entry.stockPieces)}',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.danger,
                          fontWeight: FontWeight.w600,
                        ),
                        softWrap: true,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (entry.isNegativeStock)
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.danger,
                                side: const BorderSide(color: AppColors.danger),
                              ),
                              onPressed: () => showFixStockDialog(
                                context: context,
                                itemWithStock: entry,
                              ),
                              icon: const Icon(
                                PhosphorIconsRegular.wrench,
                                size: 18,
                              ),
                              label: Text(l10n.itemsFixStock),
                            ),
                          OutlinedButton.icon(
                            onPressed: () => showAddStockDialog(
                              context: context,
                              itemWithStock: entry,
                            ),
                            icon: const Icon(
                              PhosphorIconsRegular.plus,
                              size: 18,
                            ),
                            label: Text(l10n.itemsAddStock),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }
}

class _SalesHistorySection extends StatelessWidget {
  const _SalesHistorySection({
    required this.salesHistory,
    required this.onInspectSale,
    required this.onVoidSale,
  });

  final List<SaleWithItems> salesHistory;
  final ValueChanged<SaleWithItems> onInspectSale;
  final ValueChanged<SaleWithItems> onVoidSale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    return _SectionCard(
      icon: PhosphorIconsRegular.clockCounterClockwise,
      title: l10n.reportSalesHistory,
      child: salesHistory.isEmpty
          ? EmptyState(
              icon: PhosphorIconsRegular.receipt,
              title: l10n.reportNoSalesTitle,
              message: l10n.reportNoSalesMessage,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: salesHistory.map((entry) {
                final sale = entry.sale;
                final soldAt = DateTime.fromMillisecondsSinceEpoch(
                  sale.soldAt,
                  isUtc: true,
                );
                final itemSummary = entry.items
                    .map((l) => '${l.quantity}× ${l.itemNameSnapshot}')
                    .join(', ');

                return Container(
                  key: ValueKey('history_sale_${sale.id}'),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: sale.isVoided
                        ? AppColors.surfaceMuted
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    border: Border.all(
                      color: sale.isVoided
                          ? AppColors.dangerBorder
                          : AppColors.border,
                    ),
                  ),
                  child: InkWell(
                    onTap: () => onInspectSale(entry),
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                AppDateFormat.dateTime(soldAt),
                                style: textTheme.bodySmall,
                              ),
                              if (sale.isVoided)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.dangerTint,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: AppColors.dangerBorder,
                                    ),
                                  ),
                                  child: Text(
                                    l10n.reportVoided,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.danger,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            itemSummary,
                            style: textTheme.bodyMedium?.copyWith(
                              decoration: sale.isVoided
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                            softWrap: true,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                Money.format(sale.totalCentavos),
                                style: textTheme.titleLarge?.copyWith(
                                  color: sale.isVoided
                                      ? AppColors.textSecondary
                                      : AppColors.primaryDark,
                                  decoration: sale.isVoided
                                      ? TextDecoration.lineThrough
                                      : null,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              if (!sale.isVoided)
                                OutlinedButton.icon(
                                  key: ValueKey('void_sale_btn_${sale.id}'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.danger,
                                    side: const BorderSide(
                                      color: AppColors.dangerBorder,
                                    ),
                                  ),
                                  onPressed: () => onVoidSale(entry),
                                  icon: const Icon(
                                    PhosphorIconsRegular.xCircle,
                                    size: 18,
                                  ),
                                  label: Text(l10n.reportVoidSale),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
    );
  }
}

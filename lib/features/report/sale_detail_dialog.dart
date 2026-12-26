import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../data/models/sale_models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_providers.dart';

/// Displays the full historical line items of a recorded sale and allows
/// voiding it with confirmation (restoring stock via `'void'` movements).
Future<bool> showSaleDetailDialog({
  required BuildContext context,
  required SaleWithItems saleWithItems,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => _SaleDetailDialog(saleWithItems: saleWithItems),
  );
  return result ?? false;
}

class _SaleDetailDialog extends ConsumerStatefulWidget {
  const _SaleDetailDialog({required this.saleWithItems});

  final SaleWithItems saleWithItems;

  @override
  ConsumerState<_SaleDetailDialog> createState() => _SaleDetailDialogState();
}

class _SaleDetailDialogState extends ConsumerState<_SaleDetailDialog> {
  bool _voiding = false;

  Future<void> _voidSale() async {
    if (_voiding) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.reportVoidConfirmTitle,
      body: l10n.reportVoidConfirmBody,
      confirmLabel: l10n.reportVoidSale,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _voiding = true);
    try {
      await ref
          .read(salesRepositoryProvider)
          .voidSale(widget.saleWithItems.sale.id);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() => _voiding = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorGeneric)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final sale = widget.saleWithItems.sale;
    final soldAt = DateTime.fromMillisecondsSinceEpoch(
      sale.soldAt,
      isUtc: true,
    );

    return AlertDialog(
      title: Row(
        children: [
          const Icon(
            PhosphorIconsRegular.receipt,
            color: AppColors.primary,
            size: 24,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.reportSaleDetails)),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: sale.isVoided
                          ? AppColors.dangerTint
                          : AppColors.primaryTint,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: sale.isVoided
                            ? AppColors.dangerBorder
                            : AppColors.primary,
                      ),
                    ),
                    child: Text(
                      sale.isVoided
                          ? l10n.reportVoided
                          : l10n.reportStatusActive,
                      style: textTheme.labelSmall?.copyWith(
                        color: sale.isVoided
                            ? AppColors.danger
                            : AppColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 10),
              ...widget.saleWithItems.items.map((line) {
                final unitText = line.unitType == 'pack'
                    ? l10n.unitPerPack(line.piecesPerUnit)
                    : l10n.unitPerPiece;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.itemNameSnapshot,
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          Text(
                            '${line.quantity} × ${Money.format(line.unitPriceCentavos)} ($unitText)',
                            style: textTheme.bodySmall,
                          ),
                          Text(
                            Money.format(line.lineTotalCentavos),
                            style: textTheme.titleSmall?.copyWith(
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
              const Divider(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(l10n.sellTotal, style: textTheme.titleMedium),
                  Text(
                    Money.format(sale.totalCentavos),
                    style: textTheme.titleLarge?.copyWith(
                      color: AppColors.primaryDark,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              if (sale.cashReceivedCentavos != null) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Text(l10n.sellCashReceived, style: textTheme.bodySmall),
                    Text(
                      Money.format(sale.cashReceivedCentavos!),
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
              if (sale.changeCentavos != null) ...[
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Text(l10n.sellChange, style: textTheme.bodySmall),
                    Text(
                      Money.format(sale.changeCentavos!),
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.end,
          children: [
            if (!sale.isVoided)
              OutlinedButton.icon(
                key: ValueKey('dialog_void_sale_${sale.id}'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.dangerBorder),
                ),
                onPressed: _voiding ? null : _voidSale,
                icon: const Icon(PhosphorIconsRegular.xCircle, size: 18),
                label: Text(l10n.reportVoidSale),
              ),
            OutlinedButton(
              onPressed: _voiding ? null : () => Navigator.of(context).pop(false),
              child: Text(l10n.commonClose),
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/money.dart';
import '../../data/models/item_with_stock.dart';
import '../../data/models/sale_models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_providers.dart';
import '../../state/cart_provider.dart';

/// Current Sale panel shared by the tablet/desktop side panel and the phone
/// expandable sale sheet.
class SalePanel extends ConsumerStatefulWidget {
  const SalePanel({
    super.key,
    required this.itemsById,
    this.showMoveSideButton = false,
    this.panelOnLeft = false,
    this.onTogglePanelSide,
    this.onSaleSaved,
    this.onCloseSheet,
  });

  final Map<String, ItemWithStock> itemsById;
  final bool showMoveSideButton;
  final bool panelOnLeft;
  final VoidCallback? onTogglePanelSide;
  final VoidCallback? onSaleSaved;
  final VoidCallback? onCloseSheet;

  @override
  ConsumerState<SalePanel> createState() => _SalePanelState();
}

class _SalePanelState extends ConsumerState<SalePanel> {
  late final TextEditingController _cashController;
  bool _saving = false;
  bool _undoing = false;

  @override
  void initState() {
    super.initState();
    final initialCash = ref.read(cartProvider).cashReceivedInput;
    _cashController = TextEditingController(text: initialCash);
  }

  @override
  void dispose() {
    _cashController.dispose();
    super.dispose();
  }

  Future<void> _saveSale() async {
    final cart = ref.read(cartProvider);
    if (_saving || cart.isEmpty || cart.hasInvalidCashInput) return;

    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);

    try {
      final saved = await ref.read(salesRepositoryProvider).recordSale(
            lines: cart.lines
                .map(
                  (l) => SaleLineInput(
                    itemId: l.itemId,
                    unitType: l.unitType,
                    quantity: l.quantity,
                  ),
                )
                .toList(),
            cashReceivedCentavos: cart.cashReceivedCentavos,
          );

      _cashController.clear();
      ref.read(cartProvider.notifier).markSaleSaved(
            saleId: saved.sale.id,
            totalCentavos: saved.sale.totalCentavos,
          );

      widget.onSaleSaved?.call();
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _undoLastSale(String saleId) async {
    if (_undoing) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _undoing = true);

    try {
      await ref.read(salesRepositoryProvider).voidSale(saleId);
      ref.read(cartProvider.notifier).clearLastSavedBanner();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.sellUndoneMessage)),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    } finally {
      if (mounted) setState(() => _undoing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final cart = ref.watch(cartProvider);

    // Keep controller synced if cart was cleared externally
    if (_cashController.text != cart.cashReceivedInput) {
      _cashController.value = TextEditingValue(
        text: cart.cashReceivedInput,
        selection: TextSelection.collapsed(
          offset: cart.cashReceivedInput.length,
        ),
      );
    }

    final willCauseNegativeStock = cart.lines.any((line) {
      final item = widget.itemsById[line.itemId];
      if (item == null) return false;
      final neededPieces = cart.totalPiecesInCartForItem(line.itemId);
      return item.stockPieces - neededPieces < 0;
    });

    final change = cart.changeCentavos;

    return Container(
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      PhosphorIconsRegular.receipt,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        l10n.sellCurrentSale,
                        style: textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.showMoveSideButton &&
                        widget.onTogglePanelSide != null)
                      IconButton(
                        key: const ValueKey('toggle_panel_side_btn'),
                        tooltip: widget.panelOnLeft
                            ? l10n.sellMovePanelRight
                            : l10n.sellMovePanelLeft,
                        onPressed: widget.onTogglePanelSide,
                        icon: Icon(
                          widget.panelOnLeft
                              ? PhosphorIconsRegular.arrowLineRight
                              : PhosphorIconsRegular.arrowLineLeft,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    if (!cart.isEmpty)
                      TextButton(
                        key: const ValueKey('sell_clear_cart_btn'),
                        onPressed: () {
                          _cashController.clear();
                          ref.read(cartProvider.notifier).clearCart();
                        },
                        child: Text(l10n.sellClearCart),
                      ),
                    if (widget.onCloseSheet != null)
                      IconButton(
                        tooltip: l10n.commonClose,
                        onPressed: widget.onCloseSheet,
                        icon: const Icon(PhosphorIconsRegular.x, size: 22),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Post-save Undo banner
          if (cart.lastSavedSale != null)
            Container(
              key: const ValueKey('last_sale_undo_banner'),
              margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                border: Border.all(color: AppColors.primary),
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        PhosphorIconsFill.checkCircle,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.sellSavedMessage(
                            Money.format(cart.lastSavedSale!.totalCentavos),
                          ),
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('undo_last_sale_btn'),
                    onPressed: _undoing
                        ? null
                        : () => _undoLastSale(cart.lastSavedSale!.saleId),
                    icon: const Icon(
                      PhosphorIconsRegular.arrowCounterClockwise,
                      size: 18,
                    ),
                    label: Text(l10n.commonUndo),
                  ),
                ],
              ),
            ),

          // Scrollable cart lines + checkout controls (combined scroll at tiny heights
          // or expanded list + pinned footer at comfortable heights)
          Expanded(
            child: cart.isEmpty
                ? Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            PhosphorIconsRegular.shoppingCartSimple,
                            size: 36,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            l10n.sellCartEmptyTitle,
                            style: textTheme.titleSmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.sellCartEmptyMessage,
                            style: textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: cart.lines.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final line = cart.lines[index];
                      return _CartLineTile(
                        line: line,
                        onDecrement: () => ref
                            .read(cartProvider.notifier)
                            .decrementLine(line.key),
                        onIncrement: () => ref
                            .read(cartProvider.notifier)
                            .incrementLine(line.key),
                      );
                    },
                  ),
          ),

          const Divider(height: 1),

          // Checkout summary & Save Sale button
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 340),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (willCauseNegativeStock) ...[
                    Container(
                      padding: const EdgeInsets.all(8),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: AppColors.dangerTint,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.dangerBorder),
                      ),
                      child: Text(
                        l10n.sellWillGoNegative,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.danger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],

                  // Total row
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        l10n.sellTotal,
                        style: textTheme.titleMedium,
                      ),
                      Text(
                        Money.format(cart.totalCentavos),
                        key: const ValueKey('sell_total_text'),
                        style: textTheme.headlineMedium?.copyWith(
                          color: AppColors.primaryDark,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Optional Cash Received field
                  TextField(
                    key: const ValueKey('sell_cash_field'),
                    controller: _cashController,
                    enabled: !cart.isEmpty,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.sellCashReceived,
                      prefixText: '${Money.pesoSign} ',
                      errorText: cart.hasInvalidCashInput
                          ? l10n.errorInvalidPrice
                          : null,
                      suffixIcon: cart.cashReceivedInput.isNotEmpty
                          ? IconButton(
                              tooltip: l10n.commonClose,
                              onPressed: () {
                                _cashController.clear();
                                ref
                                    .read(cartProvider.notifier)
                                    .setCashReceivedInput('');
                              },
                              icon: const Icon(PhosphorIconsRegular.x, size: 18),
                            )
                          : null,
                    ),
                    onChanged: (value) => ref
                        .read(cartProvider.notifier)
                        .setCashReceivedInput(value),
                    onSubmitted: (_) => _saveSale(),
                  ),

                  // Live Change display
                  if (change != null && !cart.isEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      key: const ValueKey('sell_change_box'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: change >= 0
                            ? AppColors.primaryTint
                            : AppColors.dangerTint,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: change >= 0
                              ? AppColors.primary
                              : AppColors.dangerBorder,
                        ),
                      ),
                      child: change >= 0
                          ? Wrap(
                              spacing: 8,
                              runSpacing: 2,
                              alignment: WrapAlignment.spaceBetween,
                              children: [
                                Text(
                                  change == 0
                                      ? l10n.sellExactCash
                                      : l10n.sellChange,
                                  style: textTheme.titleSmall?.copyWith(
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                                Text(
                                  Money.format(change),
                                  style: textTheme.titleMedium?.copyWith(
                                    color: AppColors.primaryDark,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : Text(
                              l10n.sellCashShort(Money.format(-change)),
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.danger,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ],

                  const SizedBox(height: 12),

                  // One big Save Sale button
                  FilledButton.icon(
                    key: const ValueKey('sell_save_btn'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                    ),
                    onPressed: (_saving ||
                            cart.isEmpty ||
                            cart.hasInvalidCashInput)
                        ? null
                        : _saveSale,
                    icon: const Icon(PhosphorIconsRegular.checkCircle, size: 22),
                    label: Text(l10n.sellSaveSale),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartLineTile extends StatelessWidget {
  const _CartLineTile({
    required this.line,
    required this.onDecrement,
    required this.onIncrement,
  });

  final CartLine line;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final unitLabel = line.unitType == SaleUnitType.pack
        ? l10n.unitPerPack(line.piecesPerUnit)
        : l10n.unitPerPiece;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            line.itemName,
            style: textTheme.titleSmall,
            softWrap: true,
          ),
          const SizedBox(height: 2),
          Text(
            '${Money.format(line.unitPriceCentavos)} · $unitLabel',
            style: textTheme.bodySmall,
            softWrap: true,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: OutlinedButton(
                      key: ValueKey(
                        'cart_dec_${line.itemId}_${line.unitType.dbValue}',
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: onDecrement,
                      child: const Icon(PhosphorIconsRegular.minus, size: 20),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      '${line.quantity}',
                      key: ValueKey(
                        'cart_qty_${line.itemId}_${line.unitType.dbValue}',
                      ),
                      style: textTheme.titleMedium?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: OutlinedButton(
                      key: ValueKey(
                        'cart_inc_${line.itemId}_${line.unitType.dbValue}',
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: onIncrement,
                      child: const Icon(PhosphorIconsRegular.plus, size: 20),
                    ),
                  ),
                ],
              ),
              Text(
                Money.format(line.lineTotalCentavos),
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.primaryDark,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

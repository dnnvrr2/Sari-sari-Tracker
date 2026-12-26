import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/item_with_stock.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_providers.dart';

/// Quick restock dialog. For tingi items with a pack option, allows adding
/// stock either by pieces or by packs and previews the resulting piece count.
Future<bool> showAddStockDialog({
  required BuildContext context,
  required ItemWithStock itemWithStock,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => _AddStockDialog(itemWithStock: itemWithStock),
  );
  return result ?? false;
}

class _AddStockDialog extends ConsumerStatefulWidget {
  const _AddStockDialog({required this.itemWithStock});

  final ItemWithStock itemWithStock;

  @override
  ConsumerState<_AddStockDialog> createState() => _AddStockDialogState();
}

class _AddStockDialogState extends ConsumerState<_AddStockDialog> {
  final _qtyController = TextEditingController();
  bool _byPack = false;
  bool _saving = false;
  String? _error;

  bool get _hasPackOption =>
      widget.itemWithStock.item.hasPackOption &&
      (widget.itemWithStock.item.piecesPerPack ?? 0) >= 2;

  int get _packSize => widget.itemWithStock.item.piecesPerPack ?? 1;

  int get _parsedQty => int.tryParse(_qtyController.text.trim()) ?? 0;

  int get _addedPieces => _byPack ? _parsedQty * _packSize : _parsedQty;

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final qty = int.tryParse(_qtyController.text.trim());
    if (qty == null || qty <= 0) {
      setState(() => _error = l10n.itemsOnlyPositiveNumber);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final added = _byPack ? qty * _packSize : qty;
      final note = _byPack ? 'restock_${qty}_packs_x_$_packSize' : 'restock_pcs';
      await ref.read(itemsRepositoryProvider).addStock(
            itemId: widget.itemWithStock.id,
            addedPieces: added,
            note: note,
          );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = l10n.errorGeneric;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final currentStock = widget.itemWithStock.stockPieces;
    final previewAdded = _addedPieces > 0 ? _addedPieces : 0;

    return AlertDialog(
      title: Row(
        children: [
          const Icon(
            PhosphorIconsRegular.plusCircle,
            color: AppColors.primary,
            size: 24,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.itemsAddStock)),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.itemWithStock.name,
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.itemsFixStockCurrent(currentStock),
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              if (_hasPackOption) ...[
                Text(l10n.itemsAddStockBy, style: textTheme.labelMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      key: const ValueKey('restock_unit_piece'),
                      label: Text(l10n.unitPiece),
                      selected: !_byPack,
                      onSelected: (_) => setState(() => _byPack = false),
                    ),
                    ChoiceChip(
                      key: const ValueKey('restock_unit_pack'),
                      label: Text(l10n.unitPerPack(_packSize)),
                      selected: _byPack,
                      onSelected: (_) => setState(() => _byPack = true),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ],
              TextField(
                key: const ValueKey('restock_qty_field'),
                controller: _qtyController,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: l10n.itemsAddStockQuantity,
                  errorText: _error,
                ),
                onChanged: (_) => setState(() => _error = null),
                onSubmitted: (_) => _save(),
              ),
              if (previewAdded > 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: Text(
                    l10n.itemsAddStockSummary(
                      previewAdded,
                      currentStock + previewAdded,
                    ),
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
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
            OutlinedButton(
              onPressed: _saving ? null : () => Navigator.of(context).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              key: const ValueKey('restock_save_btn'),
              onPressed: _saving ? null : _save,
              child: Text(l10n.commonSave),
            ),
          ],
        ),
      ],
    );
  }
}

/// Dialog for fixing stock count (especially negative stock) by recording an
/// explicit `'correction'` stock movement.
Future<bool> showFixStockDialog({
  required BuildContext context,
  required ItemWithStock itemWithStock,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => _FixStockDialog(itemWithStock: itemWithStock),
  );
  return result ?? false;
}

class _FixStockDialog extends ConsumerStatefulWidget {
  const _FixStockDialog({required this.itemWithStock});

  final ItemWithStock itemWithStock;

  @override
  ConsumerState<_FixStockDialog> createState() => _FixStockDialogState();
}

class _FixStockDialogState extends ConsumerState<_FixStockDialog> {
  late final TextEditingController _countController;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final suggested = widget.itemWithStock.stockPieces < 0
        ? 0
        : widget.itemWithStock.stockPieces;
    _countController = TextEditingController(text: suggested.toString());
  }

  @override
  void dispose() {
    _countController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final parsed = int.tryParse(_countController.text.trim());
    if (parsed == null || parsed < 0) {
      setState(() => _error = l10n.errorInvalidWholeNumber);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await ref.read(itemsRepositoryProvider).correctStock(
            itemId: widget.itemWithStock.id,
            targetStockPieces: parsed,
          );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = l10n.errorGeneric;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      title: Row(
        children: [
          const Icon(
            PhosphorIconsRegular.wrench,
            color: AppColors.danger,
            size: 24,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.itemsFixStockTitle)),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.itemsFixStockPrompt(widget.itemWithStock.name),
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.itemsFixStockCurrent(widget.itemWithStock.stockPieces),
                style: textTheme.bodySmall?.copyWith(
                  color: widget.itemWithStock.isNegativeStock
                      ? AppColors.danger
                      : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const ValueKey('fix_stock_field'),
                controller: _countController,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: l10n.itemsFixStockActualCount,
                  errorText: _error,
                ),
                onChanged: (_) => setState(() => _error = null),
                onSubmitted: (_) => _save(),
              ),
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
            OutlinedButton(
              onPressed: _saving ? null : () => Navigator.of(context).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              key: const ValueKey('fix_stock_save_btn'),
              onPressed: _saving ? null : _save,
              child: Text(l10n.commonSave),
            ),
          ],
        ),
      ],
    );
  }
}

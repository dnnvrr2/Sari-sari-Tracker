import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/constants/category_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/item_photo.dart';
import '../../core/widgets/responsive_card_grid.dart';
import '../../data/db/app_database.dart';
import '../../data/models/item_with_stock.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_providers.dart';
import 'add_stock_dialog.dart';
import 'deleted_items_dialog.dart';
import 'item_form_screen.dart';
import 'manage_categories_dialog.dart';

/// Screen 1: Items ("Mga Paninda")
///
/// Supports adding, editing, soft-deleting, restoring (Main Phone), quick
/// restocking (pieces or packs), fixing negative stock via correction
/// movements, managing custom categories, search, category filtering, and
/// grid/list display options.
class ItemsScreen extends ConsumerStatefulWidget {
  const ItemsScreen({super.key});

  @override
  ConsumerState<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends ConsumerState<ItemsScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategoryId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openItemForm({ItemWithStock? existing}) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ItemFormScreen(existing: existing),
      ),
    );
  }

  Future<void> _confirmAndDelete(ItemWithStock entry) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.itemsDeleteConfirmTitle,
      body: l10n.itemsDeleteConfirmBody(entry.name),
      confirmLabel: l10n.commonDelete,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    await ref.read(itemsRepositoryProvider).softDeleteItem(entry.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final itemsAsync = ref.watch(activeItemsProvider);
    final deletedItems = ref.watch(deletedItemsProvider).valueOrNull ?? const [];
    final categories = ref.watch(activeCategoriesProvider).valueOrNull ?? const [];
    final settings = ref.watch(deviceSettingsProvider).valueOrNull;

    final viewMode = settings?.itemViewMode ?? 'grid';
    final cardSize = settings?.itemCardSize ?? 'medium';
    final canRestoreDeleted = (settings?.deviceRole ?? 'standalone') != 'helper';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.itemsTitle),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Action toolbar + search + category filter
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FilledButton.icon(
                      key: const ValueKey('items_add_btn'),
                      onPressed: () => _openItemForm(),
                      icon: const Icon(PhosphorIconsRegular.plus, size: 20),
                      label: Text(l10n.itemsAdd),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          key: const ValueKey('items_categories_btn'),
                          onPressed: () => showManageCategoriesDialog(context),
                          icon: const Icon(
                            PhosphorIconsRegular.squaresFour,
                            size: 20,
                          ),
                          label: Text(l10n.itemsManageCategories),
                        ),
                        if (canRestoreDeleted && deletedItems.isNotEmpty)
                          OutlinedButton.icon(
                            key: const ValueKey('items_deleted_btn'),
                            onPressed: () => showDeletedItemsDialog(context),
                            icon: const Icon(
                              PhosphorIconsRegular.clockCounterClockwise,
                              size: 20,
                            ),
                            label: Text(
                              '${l10n.itemsDeletedList} (${deletedItems.length})',
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const ValueKey('items_search_field'),
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.itemsSearchHint,
                    prefixIcon: const Icon(
                      PhosphorIconsRegular.magnifyingGlass,
                      size: 20,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: l10n.commonClose,
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            icon: const Icon(PhosphorIconsRegular.x, size: 18),
                          )
                        : null,
                  ),
                  onChanged: (value) =>
                      setState(() => _searchQuery = value.trim().toLowerCase()),
                ),
                if (categories.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            key: const ValueKey('items_cat_all'),
                            label: Text(l10n.commonAll),
                            selected: _selectedCategoryId == null,
                            onSelected: (_) =>
                                setState(() => _selectedCategoryId = null),
                          ),
                        ),
                        ...categories.map((cat) {
                          final selected = _selectedCategoryId == cat.id;
                          final label = CategoryIcons.localizedName(
                            l10n: l10n,
                            isBuiltIn: cat.isBuiltIn,
                            builtInKey: cat.builtInKey,
                            fallbackName: cat.name,
                          );
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              key: ValueKey('items_cat_${cat.id}'),
                              avatar: Icon(
                                CategoryIcons.resolve(cat.iconKey),
                                size: 16,
                                color: selected
                                    ? AppColors.primaryDark
                                    : AppColors.textSecondary,
                              ),
                              label: Text(label),
                              selected: selected,
                              onSelected: (_) => setState(
                                () => _selectedCategoryId =
                                    selected ? null : cat.id,
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1),

          // Main items list / grid
          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (error, stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.errorGeneric),
                ),
              ),
              data: (allItems) {
                if (allItems.isEmpty) {
                  return EmptyState(
                    icon: PhosphorIconsRegular.package,
                    title: l10n.itemsEmptyTitle,
                    message: l10n.itemsEmptyMessage,
                    actionLabel: l10n.itemsAdd,
                    actionIcon: PhosphorIconsRegular.plus,
                    onAction: () => _openItemForm(),
                  );
                }

                final filtered = allItems.where((entry) {
                  if (_selectedCategoryId != null &&
                      entry.item.categoryId != _selectedCategoryId) {
                    return false;
                  }
                  if (_searchQuery.isNotEmpty &&
                      !entry.name.toLowerCase().contains(_searchQuery)) {
                    return false;
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return EmptyState(
                    icon: PhosphorIconsRegular.magnifyingGlass,
                    title: l10n.itemsNoMatchesTitle,
                    message: l10n.itemsNoMatchesMessage,
                  );
                }

                if (viewMode == 'list') {
                  return ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: filtered.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      return _ItemCard(
                        entry: filtered[index],
                        isListLayout: true,
                        cardSize: cardSize,
                        onEdit: () => _openItemForm(existing: filtered[index]),
                        onAddStock: () => showAddStockDialog(
                          context: context,
                          itemWithStock: filtered[index],
                        ),
                        onFixStock: () => showFixStockDialog(
                          context: context,
                          itemWithStock: filtered[index],
                        ),
                        onDelete: () => _confirmAndDelete(filtered[index]),
                      );
                    },
                  );
                }

                return ResponsiveCardGrid<ItemWithStock>(
                  items: filtered,
                  itemCardSize: cardSize,
                  itemBuilder: (context, entry) {
                    return _ItemCard(
                      entry: entry,
                      isListLayout: false,
                      cardSize: cardSize,
                      onEdit: () => _openItemForm(existing: entry),
                      onAddStock: () => showAddStockDialog(
                        context: context,
                        itemWithStock: entry,
                      ),
                      onFixStock: () => showFixStockDialog(
                        context: context,
                        itemWithStock: entry,
                      ),
                      onDelete: () => _confirmAndDelete(entry),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.entry,
    required this.isListLayout,
    required this.cardSize,
    required this.onEdit,
    required this.onAddStock,
    required this.onFixStock,
    required this.onDelete,
  });

  final ItemWithStock entry;
  final bool isListLayout;
  final String cardSize;
  final VoidCallback onEdit;
  final VoidCallback onAddStock;
  final VoidCallback onFixStock;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final item = entry.item;
    final Category? cat = entry.category;
    final categoryLabel = cat != null
        ? CategoryIcons.localizedName(
            l10n: l10n,
            isBuiltIn: cat.isBuiltIn,
            builtInKey: cat.builtInKey,
            fallbackName: cat.name,
          )
        : '';

    final photoHeight = switch (cardSize) {
      'small' => 96.0,
      'large' => 152.0,
      _ => 124.0,
    };
    final listPhotoSize = switch (cardSize) {
      'small' => 64.0,
      'large' => 96.0,
      _ => 78.0,
    };

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          entry.name,
          style: textTheme.titleMedium,
          softWrap: true,
        ),
        if (categoryLabel.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            categoryLabel,
            style: textTheme.bodySmall,
            softWrap: true,
          ),
        ],
        const SizedBox(height: 6),
        Text(
          Money.format(item.sellingPriceCentavos),
          style: textTheme.titleLarge?.copyWith(
            color: AppColors.primaryDark,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (item.hasPackOption &&
            item.packSellingPriceCentavos != null &&
            item.piecesPerPack != null) ...[
          const SizedBox(height: 2),
          Text(
            '${Money.format(item.packSellingPriceCentavos!)} · ${l10n.unitPerPack(item.piecesPerPack!)}',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            softWrap: true,
          ),
        ],
        const SizedBox(height: 8),
        _StockBadge(entry: entry),
        if (entry.isNegativeStock) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.dangerTint,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.dangerBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.itemsNegativeStockWarning(entry.stockPieces),
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  key: ValueKey('fix_stock_btn_${entry.id}'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                  ),
                  onPressed: onFixStock,
                  icon: const Icon(PhosphorIconsRegular.wrench, size: 18),
                  label: Text(l10n.itemsFixStock),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              key: ValueKey('add_stock_btn_${entry.id}'),
              onPressed: onAddStock,
              icon: const Icon(PhosphorIconsRegular.plus, size: 18),
              label: Text(l10n.itemsAddStock),
            ),
            OutlinedButton.icon(
              key: ValueKey('edit_item_btn_${entry.id}'),
              onPressed: onEdit,
              icon: const Icon(PhosphorIconsRegular.pencilSimple, size: 18),
              label: Text(l10n.commonEdit),
            ),
            OutlinedButton.icon(
              key: ValueKey('delete_item_btn_${entry.id}'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.dangerBorder),
              ),
              onPressed: onDelete,
              icon: const Icon(PhosphorIconsRegular.trash, size: 18),
              label: Text(l10n.commonDelete),
            ),
          ],
        ),
      ],
    );

    return Container(
      key: ValueKey('item_card_${entry.id}'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        border: Border.all(
          color: entry.isNegativeStock
              ? AppColors.dangerBorder
              : AppColors.border,
          width: entry.isNegativeStock ? 1.5 : 1,
        ),
      ),
      child: isListLayout
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ItemPhoto(
                  photoPath: item.photoPath,
                  categoryIconKey: cat?.iconKey ?? 'tag',
                  width: listPhotoSize,
                  height: listPhotoSize,
                  iconSize: 32,
                  cacheWidth: 220,
                ),
                const SizedBox(width: 12),
                Expanded(child: details),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ItemPhoto(
                  photoPath: item.photoPath,
                  categoryIconKey: cat?.iconKey ?? 'tag',
                  width: double.infinity,
                  height: photoHeight,
                  iconSize: 40,
                  cacheWidth: 360,
                ),
                const SizedBox(height: 10),
                details,
              ],
            ),
    );
  }
}

class _StockBadge extends StatelessWidget {
  const _StockBadge({required this.entry});

  final ItemWithStock entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    final bool alert = entry.isLowStock || entry.isOutOfStock;
    final String label;
    if (entry.isNegativeStock) {
      label = '${l10n.itemsOutOfStock} (${entry.stockPieces})';
    } else if (entry.stockPieces == 0) {
      label = '${l10n.itemsOutOfStock} · 0';
    } else if (entry.isLowStock) {
      label = '${l10n.itemsLowStock} · ${l10n.itemsStockLeft(entry.stockPieces)}';
    } else {
      label = l10n.itemsStockLeft(entry.stockPieces);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: alert ? AppColors.dangerTint : AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: alert ? AppColors.dangerBorder : AppColors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (alert) ...[
            const Icon(
              PhosphorIconsRegular.warningCircle,
              size: 16,
              color: AppColors.danger,
            ),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              softWrap: true,
              style: textTheme.bodySmall?.copyWith(
                color: alert ? AppColors.danger : AppColors.textSecondary,
                fontWeight: alert ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/constants/category_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/item_photo.dart';
import '../../core/widgets/responsive_card_grid.dart';
import '../../data/models/item_with_stock.dart';
import '../../data/models/sale_models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_providers.dart';
import '../../state/cart_provider.dart';
import 'resizable_split_pane.dart';
import 'sale_panel.dart';

/// Screen 2: Sell ("Ibaligya")
///
/// - Phone: full-width item catalog + sticky bottom sale bar expanding into
///   the Current Sale sheet, plus immediate post-save Undo banner.
/// - Tablet & Desktop: catalog paired with a persistent, left-or-right,
///   drag-resizable Current Sale side panel.
class SellScreen extends ConsumerStatefulWidget {
  const SellScreen({super.key});

  /// Content width threshold where Sell switches from bottom bar to side panel.
  /// Matches tablet (`800px` window minus `108px` nav rail = `691px`).
  static const double sidePanelBreakpoint = 640.0;

  @override
  ConsumerState<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends ConsumerState<SellScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategoryId;
  bool _undoing = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openPhoneSaleSheet(Map<String, ItemWithStock> itemsById) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (sheetContext) {
        final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.88;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: SizedBox(
            height: maxHeight,
            child: SalePanel(
              itemsById: itemsById,
              onCloseSheet: () => Navigator.of(sheetContext).pop(),
              onSaleSaved: () => Navigator.of(sheetContext).pop(),
            ),
          ),
        );
      },
    );
  }

  Future<void> _undoLastSale(String saleId) async {
    if (_undoing) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _undoing = true);
    try {
      await ref.read(salesRepositoryProvider).voidSale(saleId);
      ref.read(cartProvider.notifier).clearLastSavedBanner();
      messenger.showSnackBar(SnackBar(content: Text(l10n.sellUndoneMessage)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    } finally {
      if (mounted) setState(() => _undoing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final itemsAsync = ref.watch(activeItemsProvider);
    final categories =
        ref.watch(activeCategoriesProvider).valueOrNull ?? const [];
    final settings = ref.watch(deviceSettingsProvider).valueOrNull;
    final cart = ref.watch(cartProvider);

    final viewMode = settings?.itemViewMode ?? 'grid';
    final cardSize = settings?.itemCardSize ?? 'medium';
    final panelOnLeft = (settings?.salePanelSide ?? 'right') == 'left';
    final panelWidth = settings?.salePanelWidth ?? 360.0;

    final allItems = itemsAsync.valueOrNull ?? const <ItemWithStock>[];
    final itemsById = <String, ItemWithStock>{
      for (final item in allItems) item.id: item,
    };

    Widget buildCatalogPane({required bool showPhoneUndoBanner}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Search & category filter bar
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const ValueKey('sell_search_field'),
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
                            key: const ValueKey('sell_cat_all'),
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
                              key: ValueKey('sell_cat_${cat.id}'),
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

          // Phone post-save Undo banner (shown directly on Sell after sheet closes)
          if (showPhoneUndoBanner && cart.lastSavedSale != null)
            Container(
              key: const ValueKey('phone_undo_banner'),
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
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('phone_undo_sale_btn'),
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

          // Catalog items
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
              data: (items) {
                if (items.isEmpty) {
                  return EmptyState(
                    icon: PhosphorIconsRegular.storefront,
                    title: l10n.sellEmptyCatalogTitle,
                    message: l10n.sellEmptyCatalogMessage,
                    actionLabel: l10n.sellGoToItems,
                    actionIcon: PhosphorIconsRegular.package,
                    onAction: () =>
                        ref.read(selectedNavIndexProvider.notifier).state = 1,
                  );
                }

                final filtered = items.where((entry) {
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
                    itemBuilder: (context, index) => _SellItemCard(
                      entry: filtered[index],
                      isListLayout: true,
                      cardSize: cardSize,
                    ),
                  );
                }

                return ResponsiveCardGrid<ItemWithStock>(
                  items: filtered,
                  itemCardSize: cardSize,
                  itemBuilder: (context, entry) => _SellItemCard(
                    entry: entry,
                    isListLayout: false,
                    cardSize: cardSize,
                  ),
                );
              },
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.sellTitle),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final showSidePanel =
              constraints.maxWidth >= SellScreen.sidePanelBreakpoint;

          if (showSidePanel) {
            return ResizableSplitPane(
              mainChild: buildCatalogPane(showPhoneUndoBanner: false),
              panelOnLeft: panelOnLeft,
              panelWidth: panelWidth,
              onWidthCommitted: (width) {
                ref
                    .read(settingsRepositoryProvider)
                    .updateDisplayOptions(salePanelWidth: width);
              },
              sidePanel: SalePanel(
                itemsById: itemsById,
                showMoveSideButton: true,
                panelOnLeft: panelOnLeft,
                onTogglePanelSide: () {
                  ref.read(settingsRepositoryProvider).updateDisplayOptions(
                        salePanelSide: panelOnLeft ? 'right' : 'left',
                      );
                },
              ),
            );
          }

          // Phone layout: catalog + sticky bottom Current Sale summary bar
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: buildCatalogPane(showPhoneUndoBanner: true),
              ),
              if (!cart.isEmpty)
                Container(
                  key: const ValueKey('phone_sale_bar'),
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      top: BorderSide(color: AppColors.primary, width: 2),
                    ),
                  ),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.sellTotal,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            Money.format(cart.totalCentavos),
                            key: const ValueKey('phone_bar_total'),
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: AppColors.primaryDark,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                          ),
                        ],
                      ),
                      FilledButton.icon(
                        key: const ValueKey('phone_open_sale_sheet_btn'),
                        onPressed: () => _openPhoneSaleSheet(itemsById),
                        icon: const Icon(
                          PhosphorIconsRegular.receipt,
                          size: 20,
                        ),
                        label: Text(l10n.sellViewSale(cart.totalUnits)),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SellItemCard extends ConsumerWidget {
  const _SellItemCard({
    required this.entry,
    required this.isListLayout,
    required this.cardSize,
  });

  final ItemWithStock entry;
  final bool isListLayout;
  final String cardSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final cart = ref.watch(cartProvider);
    final item = entry.item;

    final pieceQty = cart.quantityFor(entry.id, SaleUnitType.piece);
    final packQty = cart.quantityFor(entry.id, SaleUnitType.pack);
    final hasPack = item.hasPackOption &&
        item.piecesPerPack != null &&
        item.packSellingPriceCentavos != null;
    final isSelected = pieceQty > 0 || packQty > 0;

    final photoHeight = switch (cardSize) {
      'small' => 96.0,
      'large' => 156.0,
      _ => 126.0,
    };
    final listPhotoSize = switch (cardSize) {
      'small' => 64.0,
      'large' => 96.0,
      _ => 80.0,
    };

    final stockAlert = entry.isLowStock || entry.isOutOfStock;
    final stockLabel = entry.isNegativeStock
        ? '${l10n.itemsOutOfStock} (${entry.stockPieces})'
        : entry.stockPieces == 0
            ? l10n.itemsOutOfStock
            : entry.isLowStock
                ? '${l10n.itemsLowStock} · ${l10n.itemsStockLeft(entry.stockPieces)}'
                : l10n.itemsStockLeft(entry.stockPieces);

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          entry.name,
          style: textTheme.titleMedium,
          softWrap: true,
        ),
        const SizedBox(height: 4),
        Text(
          Money.format(item.sellingPriceCentavos),
          style: textTheme.titleLarge?.copyWith(
            color: AppColors.primaryDark,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (hasPack) ...[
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
        const SizedBox(height: 6),
        Text(
          stockLabel,
          style: textTheme.bodySmall?.copyWith(
            color: stockAlert ? AppColors.danger : AppColors.textSecondary,
            fontWeight: stockAlert ? FontWeight.w700 : FontWeight.w400,
          ),
          softWrap: true,
        ),
        const SizedBox(height: 10),

        // Quick add / stepper controls
        if (hasPack)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                key: ValueKey('sell_add_piece_${entry.id}'),
                onPressed: () => ref
                    .read(cartProvider.notifier)
                    .addItem(entry, SaleUnitType.piece),
                child: Text(
                  pieceQty > 0
                      ? '${l10n.sellAddPiece} ($pieceQty)'
                      : l10n.sellAddPiece,
                ),
              ),
              OutlinedButton(
                key: ValueKey('sell_add_pack_${entry.id}'),
                onPressed: () => ref
                    .read(cartProvider.notifier)
                    .addItem(entry, SaleUnitType.pack),
                child: Text(
                  packQty > 0
                      ? '${l10n.sellAddPack} ($packQty)'
                      : l10n.sellAddPack,
                ),
              ),
            ],
          )
        else if (pieceQty > 0)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: OutlinedButton(
                  key: ValueKey('card_dec_${entry.id}'),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: () => ref.read(cartProvider.notifier).decrementLine(
                        CartLineKey(
                          itemId: entry.id,
                          unitType: SaleUnitType.piece,
                        ),
                      ),
                  child: const Icon(PhosphorIconsRegular.minus, size: 20),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  '$pieceQty',
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.primaryDark,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              SizedBox(
                width: 48,
                height: 48,
                child: FilledButton(
                  key: ValueKey('card_inc_${entry.id}'),
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: () => ref
                      .read(cartProvider.notifier)
                      .addItem(entry, SaleUnitType.piece),
                  child: const Icon(PhosphorIconsRegular.plus, size: 20),
                ),
              ),
            ],
          )
        else
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: ValueKey('sell_add_piece_${entry.id}'),
              onPressed: () => ref
                  .read(cartProvider.notifier)
                  .addItem(entry, SaleUnitType.piece),
              icon: const Icon(PhosphorIconsRegular.plus, size: 18),
              label: Text(l10n.commonAdd),
            ),
          ),
      ],
    );

    return Material(
      color: isSelected ? AppColors.primaryTint : AppColors.surface,
      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      child: InkWell(
        key: ValueKey('sell_item_${entry.id}'),
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        onTap: () => ref
            .read(cartProvider.notifier)
            .addItem(entry, SaleUnitType.piece),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.borderRadius),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: isListLayout
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ItemPhoto(
                      photoPath: item.photoPath,
                      categoryIconKey: entry.category?.iconKey ?? 'tag',
                      width: listPhotoSize,
                      height: listPhotoSize,
                      iconSize: 32,
                      cacheWidth: 220,
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: body),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ItemPhoto(
                      photoPath: item.photoPath,
                      categoryIconKey: entry.category?.iconKey ?? 'tag',
                      width: double.infinity,
                      height: photoHeight,
                      iconSize: 42,
                      cacheWidth: 360,
                    ),
                    const SizedBox(height: 10),
                    body,
                  ],
                ),
        ),
      ),
    );
  }
}

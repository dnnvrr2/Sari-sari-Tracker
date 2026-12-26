import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/constants/category_icons.dart';
import '../../core/services/photo_picker_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/item_photo.dart';
import '../../data/db/app_database.dart';
import '../../data/models/item_with_stock.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_providers.dart';
import 'manage_categories_dialog.dart';

/// Full-screen form for adding a new item or editing an existing item,
/// including compressed photo selection, tingi pack pricing, and stock count.
class ItemFormScreen extends ConsumerStatefulWidget {
  const ItemFormScreen({super.key, this.existing});

  final ItemWithStock? existing;

  @override
  ConsumerState<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends ConsumerState<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _sellingPriceController;
  late final TextEditingController _costPriceController;
  late final TextEditingController _stockController;
  late final TextEditingController _lowStockController;
  late final TextEditingController _piecesPerPackController;
  late final TextEditingController _packSellingPriceController;
  late final TextEditingController _packCostPriceController;

  String? _selectedCategoryId;
  String? _photoPath;
  String? _photoHash;
  bool _hasPackOption = false;
  bool _saving = false;
  bool _pickingPhoto = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final item = existing?.item;

    _nameController = TextEditingController(text: item?.name ?? '');
    _sellingPriceController = TextEditingController(
      text: item != null ? Money.formatForInput(item.sellingPriceCentavos) : '',
    );
    _costPriceController = TextEditingController(
      text: item?.costPriceCentavos != null
          ? Money.formatForInput(item!.costPriceCentavos!)
          : '',
    );
    _stockController = TextEditingController(
      text: existing != null ? existing.stockPieces.toString() : '0',
    );
    _lowStockController = TextEditingController(
      text: (item?.lowStockThreshold ?? 5).toString(),
    );
    _piecesPerPackController = TextEditingController(
      text: item?.piecesPerPack?.toString() ?? '',
    );
    _packSellingPriceController = TextEditingController(
      text: item?.packSellingPriceCentavos != null
          ? Money.formatForInput(item!.packSellingPriceCentavos!)
          : '',
    );
    _packCostPriceController = TextEditingController(
      text: item?.packCostPriceCentavos != null
          ? Money.formatForInput(item!.packCostPriceCentavos!)
          : '',
    );

    _selectedCategoryId = item?.categoryId;
    _photoPath = item?.photoPath;
    _photoHash = item?.photoHash;
    _hasPackOption = item?.hasPackOption ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _sellingPriceController.dispose();
    _costPriceController.dispose();
    _stockController.dispose();
    _lowStockController.dispose();
    _piecesPerPackController.dispose();
    _packSellingPriceController.dispose();
    _packCostPriceController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(PhotoPickChoice choice) async {
    if (_pickingPhoto) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _pickingPhoto = true);

    try {
      final bytes = await ref.read(photoPickerProvider).pickImageBytes(choice);
      if (bytes == null) return;
      final saved =
          await ref.read(photoStorageProvider).saveCompressedPhoto(bytes);
      if (!mounted) return;
      setState(() {
        _photoPath = saved.relativePath;
        _photoHash = saved.sha256Hash;
      });
      messenger.showSnackBar(SnackBar(content: Text(l10n.itemsPhotoUpdated)));
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.itemsPhotoError)));
      }
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  Future<void> _save(List<Category> categories) async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context)!;
    final categoryId = _selectedCategoryId ??
        (categories.isNotEmpty ? categories.first.id : null);
    if (categoryId == null) return;

    final sellingCentavos =
        Money.parseToCentavos(_sellingPriceController.text)!;
    final costRaw = _costPriceController.text.trim();
    final costCentavos =
        costRaw.isEmpty ? null : Money.parseToCentavos(costRaw);

    final stockPieces = int.tryParse(_stockController.text.trim()) ?? 0;
    final lowStockThreshold =
        int.tryParse(_lowStockController.text.trim()) ?? 5;

    int? piecesPerPack;
    int? packSellingCentavos;
    int? packCostCentavos;
    if (_hasPackOption) {
      piecesPerPack = int.tryParse(_piecesPerPackController.text.trim());
      packSellingCentavos =
          Money.parseToCentavos(_packSellingPriceController.text);
      final packCostRaw = _packCostPriceController.text.trim();
      packCostCentavos =
          packCostRaw.isEmpty ? null : Money.parseToCentavos(packCostRaw);
    }

    setState(() => _saving = true);
    try {
      final repo = ref.read(itemsRepositoryProvider);
      if (_isEditing) {
        await repo.updateItem(
          itemId: widget.existing!.id,
          name: _nameController.text.trim(),
          categoryId: categoryId,
          sellingPriceCentavos: sellingCentavos,
          costPriceCentavos: costCentavos,
          photoPath: _photoPath,
          photoHash: _photoHash,
          hasPackOption: _hasPackOption,
          piecesPerPack: piecesPerPack,
          packSellingPriceCentavos: packSellingCentavos,
          packCostPriceCentavos: packCostCentavos,
          lowStockThreshold: lowStockThreshold,
          targetStockPieces: stockPieces,
        );
      } else {
        await repo.createItem(
          name: _nameController.text.trim(),
          categoryId: categoryId,
          sellingPriceCentavos: sellingCentavos,
          costPriceCentavos: costCentavos,
          photoPath: _photoPath,
          photoHash: _photoHash,
          hasPackOption: _hasPackOption,
          piecesPerPack: piecesPerPack,
          packSellingPriceCentavos: packSellingCentavos,
          packCostPriceCentavos: packCostCentavos,
          initialStockPieces: stockPieces,
          lowStockThreshold: lowStockThreshold,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorGeneric)),
        );
      }
    }
  }

  Future<void> _deleteItem() async {
    final existing = widget.existing;
    if (existing == null || _saving) return;
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.itemsDeleteConfirmTitle,
      body: l10n.itemsDeleteConfirmBody(existing.name),
      confirmLabel: l10n.commonDelete,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _saving = true);
    try {
      await ref.read(itemsRepositoryProvider).softDeleteItem(existing.id);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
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
    final categoriesAsync = ref.watch(activeCategoriesProvider);
    final isMobile = ref.watch(photoPickerProvider).isMobilePlatform;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.itemsEdit : l10n.itemsAdd),
      ),
      body: categoriesAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, stackTrace) => Center(child: Text(l10n.errorGeneric)),
        data: (categories) {
          final effectiveCategoryId =
              categories.any((c) => c.id == _selectedCategoryId)
                  ? _selectedCategoryId
                  : (categories.isNotEmpty ? categories.first.id : null);
          final selectedCategory = categories
              .where((c) => c.id == effectiveCategoryId)
              .firstOrNull;

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Photo card
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppTheme.borderRadius),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.itemFieldPhoto,
                              style: textTheme.titleSmall,
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 14,
                              runSpacing: 12,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                ItemPhoto(
                                  photoPath: _photoPath,
                                  categoryIconKey:
                                      selectedCategory?.iconKey ?? 'tag',
                                  width: 96,
                                  height: 96,
                                  iconSize: 40,
                                  cacheWidth: 240,
                                ),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    if (isMobile) ...[
                                      OutlinedButton.icon(
                                        onPressed: _pickingPhoto
                                            ? null
                                            : () => _pickPhoto(
                                                  PhotoPickChoice.camera,
                                                ),
                                        icon: const Icon(
                                          PhosphorIconsRegular.camera,
                                          size: 20,
                                        ),
                                        label: Text(l10n.itemPhotoCamera),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: _pickingPhoto
                                            ? null
                                            : () => _pickPhoto(
                                                  PhotoPickChoice.gallery,
                                                ),
                                        icon: const Icon(
                                          PhosphorIconsRegular.image,
                                          size: 20,
                                        ),
                                        label: Text(l10n.itemPhotoGallery),
                                      ),
                                    ] else
                                      OutlinedButton.icon(
                                        key: const ValueKey('pick_photo_file'),
                                        onPressed: _pickingPhoto
                                            ? null
                                            : () => _pickPhoto(
                                                  PhotoPickChoice.file,
                                                ),
                                        icon: const Icon(
                                          PhosphorIconsRegular.image,
                                          size: 20,
                                        ),
                                        label: Text(l10n.itemPhotoPickFile),
                                      ),
                                    if (_photoPath != null)
                                      OutlinedButton.icon(
                                        key: const ValueKey('remove_photo_btn'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: AppColors.danger,
                                          side: const BorderSide(
                                            color: AppColors.dangerBorder,
                                          ),
                                        ),
                                        onPressed: _pickingPhoto
                                            ? null
                                            : () => setState(() {
                                                  _photoPath = null;
                                                  _photoHash = null;
                                                }),
                                        icon: const Icon(
                                          PhosphorIconsRegular.trash,
                                          size: 20,
                                        ),
                                        label: Text(l10n.itemPhotoRemove),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Name
                      TextFormField(
                        key: const ValueKey('item_name_field'),
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: l10n.itemFieldName,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return l10n.errorRequiredField;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Category selector + Add Category button
                      Text(
                        l10n.itemFieldCategory,
                        style: textTheme.labelMedium,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ...categories.map((cat) {
                            final selected = cat.id == effectiveCategoryId;
                            final label = CategoryIcons.localizedName(
                              l10n: l10n,
                              isBuiltIn: cat.isBuiltIn,
                              builtInKey: cat.builtInKey,
                              fallbackName: cat.name,
                            );
                            return ChoiceChip(
                              key: ValueKey('form_cat_${cat.id}'),
                              avatar: Icon(
                                CategoryIcons.resolve(cat.iconKey),
                                size: 18,
                                color: selected
                                    ? AppColors.primaryDark
                                    : AppColors.textSecondary,
                              ),
                              label: Text(label),
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _selectedCategoryId = cat.id),
                            );
                          }),
                          ActionChip(
                            key: const ValueKey('form_add_category_chip'),
                            avatar: const Icon(
                              PhosphorIconsRegular.plus,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            label: Text(l10n.itemsAddCategory),
                            onPressed: () async {
                              final newId = await showCategoryEditorDialog(
                                context: context,
                              );
                              if (newId != null && mounted) {
                                setState(() => _selectedCategoryId = newId);
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Piece selling price
                      TextFormField(
                        key: const ValueKey('item_price_field'),
                        controller: _sellingPriceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.itemFieldSellingPrice,
                          prefixText: '${Money.pesoSign} ',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return l10n.errorRequiredField;
                          }
                          if (Money.parseToCentavos(value) == null) {
                            return l10n.errorInvalidPrice;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Optional piece cost price
                      TextFormField(
                        key: const ValueKey('item_cost_field'),
                        controller: _costPriceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.itemFieldCostPrice,
                          prefixText: '${Money.pesoSign} ',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return null;
                          }
                          if (Money.parseToCentavos(value) == null) {
                            return l10n.errorInvalidPrice;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),

                      // Tingi pack section
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppTheme.borderRadius),
                          border: Border.all(
                            color: _hasPackOption
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SwitchListTile(
                              key: const ValueKey('item_tingi_switch'),
                              title: Text(
                                l10n.itemTingiToggle,
                                style: textTheme.titleSmall,
                              ),
                              value: _hasPackOption,
                              activeThumbColor: AppColors.primary,
                              onChanged: (value) =>
                                  setState(() => _hasPackOption = value),
                            ),
                            if (_hasPackOption)
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 0, 14, 14),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const Divider(height: 16),
                                    TextFormField(
                                      key: const ValueKey(
                                        'item_pack_size_field',
                                      ),
                                      controller: _piecesPerPackController,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      decoration: InputDecoration(
                                        labelText: l10n.itemFieldPiecesPerPack,
                                      ),
                                      validator: (value) {
                                        if (!_hasPackOption) return null;
                                        final parsed = int.tryParse(
                                          value?.trim() ?? '',
                                        );
                                        if (parsed == null) {
                                          return l10n.errorInvalidWholeNumber;
                                        }
                                        if (parsed < 2) {
                                          return l10n.errorPackSizeTooSmall;
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    TextFormField(
                                      key: const ValueKey(
                                        'item_pack_price_field',
                                      ),
                                      controller: _packSellingPriceController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      decoration: InputDecoration(
                                        labelText:
                                            l10n.itemFieldPackSellingPrice,
                                        prefixText: '${Money.pesoSign} ',
                                      ),
                                      validator: (value) {
                                        if (!_hasPackOption) return null;
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return l10n.errorRequiredField;
                                        }
                                        if (Money.parseToCentavos(value) ==
                                            null) {
                                          return l10n.errorInvalidPrice;
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    TextFormField(
                                      key: const ValueKey(
                                        'item_pack_cost_field',
                                      ),
                                      controller: _packCostPriceController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      decoration: InputDecoration(
                                        labelText: l10n.itemFieldPackCostPrice,
                                        prefixText: '${Money.pesoSign} ',
                                      ),
                                      validator: (value) {
                                        if (!_hasPackOption ||
                                            value == null ||
                                            value.trim().isEmpty) {
                                          return null;
                                        }
                                        if (Money.parseToCentavos(value) ==
                                            null) {
                                          return l10n.errorInvalidPrice;
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Stock count
                      TextFormField(
                        key: const ValueKey('item_stock_field'),
                        controller: _stockController,
                        keyboardType: const TextInputType.numberWithOptions(
                          signed: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'-?\d*')),
                        ],
                        decoration: InputDecoration(
                          labelText: l10n.itemFieldStock,
                        ),
                        validator: (value) {
                          final parsed = int.tryParse(value?.trim() ?? '');
                          if (parsed == null) {
                            return l10n.errorInvalidWholeNumber;
                          }
                          if (!_isEditing && parsed < 0) {
                            return l10n.errorInvalidWholeNumber;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Low-stock threshold
                      TextFormField(
                        key: const ValueKey('item_low_stock_field'),
                        controller: _lowStockController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          labelText: l10n.itemFieldLowStockLevel,
                        ),
                        validator: (value) {
                          final parsed = int.tryParse(value?.trim() ?? '');
                          if (parsed == null || parsed < 0) {
                            return l10n.errorInvalidWholeNumber;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // Save button
                      FilledButton.icon(
                        key: const ValueKey('item_save_btn'),
                        onPressed: _saving ? null : () => _save(categories),
                        icon: const Icon(PhosphorIconsRegular.check, size: 20),
                        label: Text(l10n.commonSave),
                      ),

                      if (_isEditing) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          key: const ValueKey('item_delete_btn'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.danger,
                            side: const BorderSide(
                              color: AppColors.dangerBorder,
                            ),
                          ),
                          onPressed: _saving ? null : _deleteItem,
                          icon: const Icon(
                            PhosphorIconsRegular.trash,
                            size: 20,
                          ),
                          label: Text(l10n.itemsDelete),
                        ),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

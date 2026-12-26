import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/constants/category_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../data/db/app_database.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_providers.dart';

/// Shows the category manager dialog where users view the 10 built-in
/// categories and add, edit, or delete their own custom categories with icons.
Future<void> showManageCategoriesDialog(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (_) => const _ManageCategoriesDialog(),
  );
}

/// Shows a focused dialog to create or edit a single custom category and
/// returns the created/edited category ID, or `null` if cancelled.
Future<String?> showCategoryEditorDialog({
  required BuildContext context,
  Category? existing,
}) async {
  return showDialog<String>(
    context: context,
    builder: (_) => _CategoryEditorDialog(existing: existing),
  );
}

class _ManageCategoriesDialog extends ConsumerWidget {
  const _ManageCategoriesDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final categoriesAsync = ref.watch(activeCategoriesProvider);

    return AlertDialog(
      title: Row(
        children: [
          const Icon(
            PhosphorIconsRegular.squaresFour,
            color: AppColors.primary,
            size: 24,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.itemsManageCategories)),
        ],
      ),
      content: SizedBox(
        width: 460,
        child: categoriesAsync.when(
          loading: () => const SizedBox(
            height: 120,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          ),
          error: (error, stackTrace) => Text(l10n.errorGeneric),
          data: (categories) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton.icon(
                    key: const ValueKey('add_category_btn'),
                    onPressed: () => showCategoryEditorDialog(context: context),
                    icon: const Icon(PhosphorIconsRegular.plus, size: 20),
                    label: Text(l10n.itemsAddCategory),
                  ),
                  const SizedBox(height: 14),
                  ...categories.map((cat) {
                    final label = CategoryIcons.localizedName(
                      l10n: l10n,
                      isBuiltIn: cat.isBuiltIn,
                      builtInKey: cat.builtInKey,
                      fallbackName: cat.name,
                    );
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius:
                            BorderRadius.circular(AppTheme.borderRadius),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Icon(
                              CategoryIcons.resolve(cat.iconKey),
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(label, style: textTheme.titleSmall),
                                Text(
                                  cat.isBuiltIn
                                      ? l10n.itemsCategoryBuiltIn
                                      : l10n.itemsCategoryCustom,
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (!cat.isBuiltIn) ...[
                            IconButton(
                              tooltip: l10n.commonEdit,
                              onPressed: () => showCategoryEditorDialog(
                                context: context,
                                existing: cat,
                              ),
                              icon: const Icon(
                                PhosphorIconsRegular.pencilSimple,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.commonDelete,
                              onPressed: () async {
                                final confirmed = await showConfirmDialog(
                                  context: context,
                                  title: l10n.itemsDeleteCategoryTitle,
                                  body: l10n.itemsDeleteCategoryBody(cat.name),
                                  confirmLabel: l10n.commonDelete,
                                  isDestructive: true,
                                );
                                if (!confirmed) return;
                                await ref
                                    .read(categoriesRepositoryProvider)
                                    .softDeleteCustomCategory(cat.id);
                              },
                              icon: const Icon(
                                PhosphorIconsRegular.trash,
                                color: AppColors.danger,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonClose),
        ),
      ],
    );
  }
}

class _CategoryEditorDialog extends ConsumerStatefulWidget {
  const _CategoryEditorDialog({this.existing});

  final Category? existing;

  @override
  ConsumerState<_CategoryEditorDialog> createState() =>
      _CategoryEditorDialogState();
}

class _CategoryEditorDialogState extends ConsumerState<_CategoryEditorDialog> {
  late final TextEditingController _nameController;
  late String _selectedIconKey;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _selectedIconKey = widget.existing?.iconKey ?? 'tag';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l10n.errorRequiredField);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final repo = ref.read(categoriesRepositoryProvider);
      if (widget.existing == null) {
        final created = await repo.createCustomCategory(
          name: name,
          iconKey: _selectedIconKey,
        );
        if (mounted) Navigator.of(context).pop(created.id);
      } else {
        await repo.updateCustomCategory(
          id: widget.existing!.id,
          name: name,
          iconKey: _selectedIconKey,
        );
        if (mounted) Navigator.of(context).pop(widget.existing!.id);
      }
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
    final iconKeys = CategoryIcons.selectableKeys;

    return AlertDialog(
      title: Text(
        widget.existing == null
            ? l10n.itemsAddCategory
            : l10n.itemsEditCategory,
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const ValueKey('category_name_field'),
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.itemsCategoryName,
                  errorText: _error,
                ),
                onChanged: (_) => setState(() => _error = null),
                onSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 16),
              Text(l10n.itemsChooseIcon, style: textTheme.labelMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: iconKeys.map((key) {
                  final selected = key == _selectedIconKey;
                  return Material(
                    color: selected ? AppColors.primaryTint : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    child: InkWell(
                      key: ValueKey('cat_icon_$key'),
                      onTap: () => setState(() => _selectedIconKey = key),
                      borderRadius:
                          BorderRadius.circular(AppTheme.borderRadius),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(AppTheme.borderRadius),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : AppColors.border,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: Icon(
                          CategoryIcons.resolve(key),
                          color: selected
                              ? AppColors.primaryDark
                              : AppColors.textPrimary,
                          size: 24,
                        ),
                      ),
                    ),
                  );
                }).toList(),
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
              onPressed: _saving ? null : () => Navigator.of(context).pop(),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              key: const ValueKey('category_save_btn'),
              onPressed: _saving ? null : _save,
              child: Text(l10n.commonSave),
            ),
          ],
        ),
      ],
    );
  }
}

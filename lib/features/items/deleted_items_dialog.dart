import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/item_photo.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_providers.dart';

/// Main-Phone-only dialog listing soft-deleted items so the store owner can
/// restore them cleanly.
Future<void> showDeletedItemsDialog(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (_) => const _DeletedItemsDialog(),
  );
}

class _DeletedItemsDialog extends ConsumerWidget {
  const _DeletedItemsDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final deletedAsync = ref.watch(deletedItemsProvider);

    return AlertDialog(
      title: Row(
        children: [
          const Icon(
            PhosphorIconsRegular.clockCounterClockwise,
            color: AppColors.primary,
            size: 24,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.itemsDeletedList)),
        ],
      ),
      content: SizedBox(
        width: 480,
        child: deletedAsync.when(
          loading: () => const SizedBox(
            height: 100,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          ),
          error: (error, stackTrace) => Text(l10n.errorGeneric),
          data: (deletedItems) {
            if (deletedItems.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  l10n.itemsDeletedEmpty,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              );
            }
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: deletedItems.map((entry) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius:
                          BorderRadius.circular(AppTheme.borderRadius),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            ItemPhoto(
                              photoPath: entry.item.photoPath,
                              categoryIconKey:
                                  entry.category?.iconKey ?? 'tag',
                              width: 48,
                              height: 48,
                              iconSize: 22,
                              cacheWidth: 120,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.name,
                                    style: textTheme.titleSmall,
                                  ),
                                  Text(
                                    '${Money.format(entry.item.sellingPriceCentavos)} · ${l10n.itemsStockLeft(entry.stockPieces)}',
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: OutlinedButton.icon(
                            key: ValueKey('restore_item_${entry.id}'),
                            onPressed: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              await ref
                                  .read(itemsRepositoryProvider)
                                  .restoreDeletedItem(entry.id);
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    l10n.itemsRestoredMessage(entry.name),
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(
                              PhosphorIconsRegular.arrowCounterClockwise,
                              size: 18,
                            ),
                            label: Text(l10n.itemsRestore),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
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

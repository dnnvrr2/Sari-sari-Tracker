import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';

/// Live preview widget inside Settings showing how items and prices look
/// with the user's active text size, Grid/List view mode, and item size.
class DisplayPreviewCard extends StatelessWidget {
  const DisplayPreviewCard({
    super.key,
    required this.itemViewMode,
    required this.itemCardSize,
    required this.salePanelSide,
  });

  final String itemViewMode;
  final String itemCardSize;
  final String salePanelSide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final isList = itemViewMode == 'list';

    final gridPhotoHeight = switch (itemCardSize) {
      'small' => 64.0,
      'large' => 112.0,
      _ => 86.0,
    };
    final listPhotoSize = switch (itemCardSize) {
      'small' => 52.0,
      'large' => 84.0,
      _ => 68.0,
    };

    final iconBox = Container(
      width: isList ? listPhotoSize : double.infinity,
      height: isList ? listPhotoSize : gridPhotoHeight,
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Center(
        child: Icon(
          PhosphorIconsRegular.coffee,
          size: 30,
          color: AppColors.primary,
        ),
      ),
    );

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.settingsPreviewItemName,
          style: textTheme.titleMedium,
          softWrap: true,
        ),
        const SizedBox(height: 2),
        Text(
          Money.format(900),
          style: textTheme.titleLarge?.copyWith(
            color: AppColors.primaryDark,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          l10n.settingsPreviewStock,
          style: textTheme.bodySmall,
          softWrap: true,
        ),
      ],
    );

    return Container(
      key: const ValueKey('settings_live_preview'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.settingsLivePreview,
            style: textTheme.labelMedium,
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isList ? 460 : 260),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                border: Border.all(color: AppColors.border),
              ),
              child: isList
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        iconBox,
                        const SizedBox(width: 12),
                        Expanded(child: details),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        iconBox,
                        const SizedBox(height: 8),
                        details,
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/services/backup_service.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_providers.dart';
import '../../state/sync_provider.dart';
import 'display_preview_card.dart';

/// Screen 4: Settings ("Settings")
///
/// - Store name (synced) & Device name & Language (per-device)
/// - Display Options with live preview & Reset to default (per-device)
/// - Single-file Backup & Restore (guarded to Main Phone / standalone only)
/// - Local Sync section (wired in Step 6 via optional [syncSection] builder)
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key, this.syncSection});

  final Widget? syncSection;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _storeNameController = TextEditingController();
  final _deviceNameController = TextEditingController();
  bool _storeInitialized = false;
  bool _deviceInitialized = false;
  bool _busyBackup = false;
  double? _sliderPreviewScale;

  @override
  void dispose() {
    _storeNameController.dispose();
    _deviceNameController.dispose();
    super.dispose();
  }

  Future<void> _saveStoreName() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    await ref
        .read(settingsRepositoryProvider)
        .updateStoreName(_storeNameController.text);
    if (mounted) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.settingsStoreSaved)));
    }
  }

  Future<void> _saveDeviceName() async {
    await ref
        .read(settingsRepositoryProvider)
        .updateDeviceName(_deviceNameController.text);
  }

  Future<void> _createBackup() async {
    if (_busyBackup) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busyBackup = true);

    try {
      final path = await ref.read(backupServiceProvider).pickAndExportBackup(
            db: ref.read(appDatabaseProvider),
            photoStorage: ref.read(photoStorageProvider),
          );
      if (path != null && mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.settingsBackupCreated(path))),
        );
      }
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
      }
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  Future<void> _restoreBackup() async {
    if (_busyBackup) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final backupService = ref.read(backupServiceProvider);

    setState(() => _busyBackup = true);
    try {
      final file = await backupService.pickBackupFileToRestore();
      if (file == null || !mounted) return;

      final BackupPreview preview;
      try {
        preview = await backupService.inspectBackupFile(file);
      } on InvalidBackupException {
        if (mounted) {
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.settingsRestoreInvalid)),
          );
        }
        return;
      }

      if (!mounted) return;
      final confirmed = await showConfirmDialog(
        context: context,
        title: l10n.settingsRestoreConfirmTitle,
        body: l10n.settingsRestoreConfirmBody(
          AppDateFormat.dateTime(preview.createdAt),
          preview.itemCount,
          preview.saleCount,
        ),
        confirmLabel: l10n.commonRestore,
        isDestructive: true,
      );
      if (!confirmed || !mounted) return;

      final newEpoch = await backupService.restoreBackupFromFile(
        db: ref.read(appDatabaseProvider),
        photoStorage: ref.read(photoStorageProvider),
        zipFile: file,
      );

      // Notify connected Helpers on Main Phone to wipe stale data & sync fresh
      final syncController = ref.read(localSyncControllerProvider);
      if (syncController.server.isRunning) {
        await syncController.server.notifyEpochChanged(newEpoch);
      }

      // Re-sync text controllers with restored store name
      final restoredStore =
          await ref.read(settingsRepositoryProvider).getStoreProfile();
      _storeNameController.text = restoredStore.storeName;

      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.settingsRestoreSuccess)),
        );
      }
    } on RestoreNotAllowedOnHelperException {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.settingsRestoreHelperBlocked)),
        );
      }
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
      }
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final settingsAsync = ref.watch(deviceSettingsProvider);
    final storeAsync = ref.watch(storeProfileProvider);

    final store = storeAsync.valueOrNull;
    if (store != null && !_storeInitialized) {
      _storeNameController.text = store.storeName;
      _storeInitialized = true;
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: settingsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, stackTrace) => Center(child: Text(l10n.errorGeneric)),
        data: (DeviceSettingsTableData settings) {
          if (!_deviceInitialized) {
            _deviceNameController.text = settings.deviceName;
            _deviceInitialized = true;
          }

          final currentScale = _sliderPreviewScale ?? settings.textScale;
          final percent = (currentScale * 100).round();
          final isHelper = settings.deviceRole == 'helper';

          final lastBackupDate = settings.lastBackupAt != null
              ? DateTime.fromMillisecondsSinceEpoch(
                  settings.lastBackupAt!,
                  isUtc: true,
                )
              : null;
          final isBackupOverdue = lastBackupDate != null &&
              DateTime.now().toUtc().difference(lastBackupDate).inDays >=
                  settings.backupReminderDays;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                key: const ValueKey('settings_list_view'),
                padding: const EdgeInsets.all(14),
                children: [
                  // 1. Store & Language
                  _SettingsCard(
                    icon: PhosphorIconsRegular.storefront,
                    title: l10n.settingsStoreSection,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          key: const ValueKey('settings_store_name_field'),
                          controller: _storeNameController,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            labelText: l10n.settingsStoreName,
                            hintText: l10n.settingsStoreNameHint,
                          ),
                          onSubmitted: (_) => _saveStoreName(),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FilledButton.icon(
                            key: const ValueKey('settings_save_store_btn'),
                            onPressed: _saveStoreName,
                            icon: const Icon(
                              PhosphorIconsRegular.check,
                              size: 18,
                            ),
                            label: Text(l10n.commonSave),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          key: const ValueKey('settings_device_name_field'),
                          controller: _deviceNameController,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            labelText: l10n.settingsDeviceName,
                          ),
                          onSubmitted: (_) => _saveDeviceName(),
                          onEditingComplete: _saveDeviceName,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          l10n.settingsLanguage,
                          style: textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ChoiceChip(
                              key: const ValueKey('settings_lang_ceb'),
                              label: Text(l10n.languageBisaya),
                              selected: settings.languageCode == 'ceb',
                              onSelected: (_) => ref
                                  .read(settingsRepositoryProvider)
                                  .updateLanguage('ceb'),
                            ),
                            ChoiceChip(
                              key: const ValueKey('settings_lang_en'),
                              label: Text(l10n.languageEnglish),
                              selected: settings.languageCode == 'en',
                              onSelected: (_) => ref
                                  .read(settingsRepositoryProvider)
                                  .updateLanguage('en'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 2. Display Options (per-device)
                  _SettingsCard(
                    icon: PhosphorIconsRegular.slidersHorizontal,
                    title: l10n.settingsDisplaySection,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Text size presets + slider (85% to 160%)
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              l10n.settingsTextSize,
                              style: textTheme.titleSmall,
                            ),
                            Text(
                              l10n.settingsTextScalePercent(percent),
                              key: const ValueKey('settings_text_scale_label'),
                              style: textTheme.titleSmall?.copyWith(
                                color: AppColors.primaryDark,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _ScalePresetChip(
                              chipKey: const ValueKey('text_preset_small'),
                              label: l10n.settingsTextSizeSmall,
                              value: 0.85,
                              current: currentScale,
                              onSelect: (v) {
                                setState(() => _sliderPreviewScale = null);
                                ref
                                    .read(settingsRepositoryProvider)
                                    .updateDisplayOptions(textScale: v);
                              },
                            ),
                            _ScalePresetChip(
                              chipKey: const ValueKey('text_preset_medium'),
                              label: l10n.settingsTextSizeMedium,
                              value: 1.00,
                              current: currentScale,
                              onSelect: (v) {
                                setState(() => _sliderPreviewScale = null);
                                ref
                                    .read(settingsRepositoryProvider)
                                    .updateDisplayOptions(textScale: v);
                              },
                            ),
                            _ScalePresetChip(
                              chipKey: const ValueKey('text_preset_large'),
                              label: l10n.settingsTextSizeLarge,
                              value: 1.25,
                              current: currentScale,
                              onSelect: (v) {
                                setState(() => _sliderPreviewScale = null);
                                ref
                                    .read(settingsRepositoryProvider)
                                    .updateDisplayOptions(textScale: v);
                              },
                            ),
                            _ScalePresetChip(
                              chipKey: const ValueKey('text_preset_xl'),
                              label: l10n.settingsTextSizeExtraLarge,
                              value: 1.50,
                              current: currentScale,
                              onSelect: (v) {
                                setState(() => _sliderPreviewScale = null);
                                ref
                                    .read(settingsRepositoryProvider)
                                    .updateDisplayOptions(textScale: v);
                              },
                            ),
                          ],
                        ),
                        Slider(
                          key: const ValueKey('settings_text_slider'),
                          value: currentScale.clamp(
                            SettingsRepository.minTextScale,
                            SettingsRepository.maxTextScale,
                          ),
                          min: SettingsRepository.minTextScale,
                          max: SettingsRepository.maxTextScale,
                          divisions: 15, // 5% increments from 85% to 160%
                          activeColor: AppColors.primary,
                          label: '$percent%',
                          onChanged: (v) {
                            setState(() => _sliderPreviewScale = v);
                          },
                          onChangeEnd: (v) {
                            setState(() => _sliderPreviewScale = null);
                            ref
                                .read(settingsRepositoryProvider)
                                .updateDisplayOptions(textScale: v);
                          },
                        ),
                        const SizedBox(height: 12),

                        // Item view: Grid or List
                        Text(
                          l10n.settingsItemView,
                          style: textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ChoiceChip(
                              key: const ValueKey('settings_view_grid'),
                              avatar: const Icon(
                                PhosphorIconsRegular.squaresFour,
                                size: 18,
                              ),
                              label: Text(l10n.settingsViewGrid),
                              selected: settings.itemViewMode == 'grid',
                              onSelected: (_) => ref
                                  .read(settingsRepositoryProvider)
                                  .updateDisplayOptions(itemViewMode: 'grid'),
                            ),
                            ChoiceChip(
                              key: const ValueKey('settings_view_list'),
                              avatar: const Icon(
                                PhosphorIconsRegular.listBullets,
                                size: 18,
                              ),
                              label: Text(l10n.settingsViewList),
                              selected: settings.itemViewMode == 'list',
                              onSelected: (_) => ref
                                  .read(settingsRepositoryProvider)
                                  .updateDisplayOptions(itemViewMode: 'list'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Item size: Small, Medium, Large
                        Text(
                          l10n.settingsItemSize,
                          style: textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ChoiceChip(
                              key: const ValueKey('settings_size_small'),
                              label: Text(l10n.settingsTextSizeSmall),
                              selected: settings.itemCardSize == 'small',
                              onSelected: (_) => ref
                                  .read(settingsRepositoryProvider)
                                  .updateDisplayOptions(itemCardSize: 'small'),
                            ),
                            ChoiceChip(
                              key: const ValueKey('settings_size_medium'),
                              label: Text(l10n.settingsTextSizeMedium),
                              selected: settings.itemCardSize == 'medium',
                              onSelected: (_) => ref
                                  .read(settingsRepositoryProvider)
                                  .updateDisplayOptions(itemCardSize: 'medium'),
                            ),
                            ChoiceChip(
                              key: const ValueKey('settings_size_large'),
                              label: Text(l10n.settingsTextSizeLarge),
                              selected: settings.itemCardSize == 'large',
                              onSelected: (_) => ref
                                  .read(settingsRepositoryProvider)
                                  .updateDisplayOptions(itemCardSize: 'large'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Desktop/tablet sale panel side
                        Text(
                          l10n.settingsSalePanelSide,
                          style: textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ChoiceChip(
                              key: const ValueKey('settings_panel_left'),
                              label: Text(l10n.settingsSideLeft),
                              selected: settings.salePanelSide == 'left',
                              onSelected: (_) => ref
                                  .read(settingsRepositoryProvider)
                                  .updateDisplayOptions(salePanelSide: 'left'),
                            ),
                            ChoiceChip(
                              key: const ValueKey('settings_panel_right'),
                              label: Text(l10n.settingsSideRight),
                              selected: settings.salePanelSide == 'right',
                              onSelected: (_) => ref
                                  .read(settingsRepositoryProvider)
                                  .updateDisplayOptions(salePanelSide: 'right'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Live preview box
                        DisplayPreviewCard(
                          itemViewMode: settings.itemViewMode,
                          itemCardSize: settings.itemCardSize,
                          salePanelSide: settings.salePanelSide,
                        ),
                        const SizedBox(height: 14),

                        // Reset to default button
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton.icon(
                            key: const ValueKey('settings_reset_display_btn'),
                            onPressed: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              setState(() => _sliderPreviewScale = null);
                              await ref
                                  .read(settingsRepositoryProvider)
                                  .resetDisplayDefaults();
                              if (mounted) {
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.settingsDisplayResetDone),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(
                              PhosphorIconsRegular.arrowCounterClockwise,
                              size: 18,
                            ),
                            label: Text(l10n.settingsResetDisplay),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 3. Backup & Restore
                  _SettingsCard(
                    icon: PhosphorIconsRegular.archive,
                    title: l10n.settingsBackupSection,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Regular backup reminder banner
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isBackupOverdue
                                ? AppColors.dangerTint
                                : AppColors.primaryTint,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isBackupOverdue
                                  ? AppColors.dangerBorder
                                  : AppColors.primary,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                isBackupOverdue
                                    ? PhosphorIconsRegular.warningCircle
                                    : PhosphorIconsRegular.info,
                                size: 20,
                                color: isBackupOverdue
                                    ? AppColors.danger
                                    : AppColors.primaryDark,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  isBackupOverdue
                                      ? l10n.settingsBackupOverdue(
                                          settings.backupReminderDays,
                                        )
                                      : l10n.settingsBackupReminder,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: isBackupOverdue
                                        ? AppColors.danger
                                        : AppColors.primaryDark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          lastBackupDate != null
                              ? l10n.settingsLastBackup(
                                  AppDateFormat.dateTime(lastBackupDate),
                                )
                              : l10n.settingsNeverBackedUp,
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              key: const ValueKey('settings_backup_btn'),
                              onPressed: _busyBackup ? null : _createBackup,
                              icon: const Icon(
                                PhosphorIconsRegular.export,
                                size: 20,
                              ),
                              label: Text(l10n.settingsBackupNow),
                            ),
                            OutlinedButton.icon(
                              key: const ValueKey('settings_restore_btn'),
                              onPressed: (_busyBackup || isHelper)
                                  ? null
                                  : _restoreBackup,
                              icon: const Icon(
                                PhosphorIconsRegular.arrowCounterClockwise,
                                size: 20,
                              ),
                              label: Text(l10n.settingsRestoreBackup),
                            ),
                          ],
                        ),
                        if (isHelper) ...[
                          const SizedBox(height: 10),
                          Text(
                            l10n.settingsRestoreHelperBlocked,
                            key: const ValueKey(
                              'settings_restore_helper_notice',
                            ),
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.danger,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // 4. Local Sync section (wired in Step 6)
                  if (widget.syncSection != null) ...[
                    const SizedBox(height: 14),
                    widget.syncSection!,
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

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
              Icon(icon, size: 22, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: textTheme.titleMedium)),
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

class _ScalePresetChip extends StatelessWidget {
  const _ScalePresetChip({
    required this.chipKey,
    required this.label,
    required this.value,
    required this.current,
    required this.onSelect,
  });

  final Key chipKey;
  final String label;
  final double value;
  final double current;
  final ValueChanged<double> onSelect;

  @override
  Widget build(BuildContext context) {
    final selected = (current - value).abs() < 0.02;
    return ChoiceChip(
      key: chipKey,
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelect(value),
    );
  }
}

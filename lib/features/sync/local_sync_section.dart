import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../data/db/app_database.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_providers.dart';
import '../../state/sync_provider.dart';
import '../../sync/helper_sync_client.dart';
import '../../sync/main_phone_server.dart';
import '../../sync/mdns_discovery_service.dart';

/// Local Sync section inside Settings for family devices on the same Wi-Fi or
/// hotspot (zero cloud, zero internet, zero QR/code typing).
class LocalSyncSection extends ConsumerStatefulWidget {
  const LocalSyncSection({super.key});

  @override
  ConsumerState<LocalSyncSection> createState() => _LocalSyncSectionState();
}

class _LocalSyncSectionState extends ConsumerState<LocalSyncSection> {
  final _addressController = TextEditingController();
  bool _showAdvanced = false;
  bool _busyRole = false;
  String? _addressError;
  List<String> _localIps = const <String>[];

  @override
  void initState() {
    super.initState();
    _loadLocalIps();
  }

  Future<void> _loadLocalIps() async {
    final ips = await MdnsDiscoveryService.getLocalIpv4Addresses();
    if (mounted) {
      setState(() => _localIps = ips);
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  (String, int)? _parseAddress(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final parts = trimmed.split(':');
    if (parts.length == 1) {
      return (parts[0], MainPhoneServer.defaultPort);
    }
    if (parts.length == 2) {
      final host = parts[0].trim();
      final port = int.tryParse(parts[1].trim());
      if (host.isNotEmpty && port != null && port > 0 && port <= 65535) {
        return (host, port);
      }
    }
    return null;
  }

  Future<void> _switchRole(String role) async {
    if (_busyRole) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busyRole = true);
    try {
      await ref.read(localSyncControllerProvider).setDeviceRole(
            role,
            foregroundTitle: l10n.syncForegroundTitle,
            foregroundBody: l10n.syncForegroundBody,
          );
      if (role == 'main') {
        await _loadLocalIps();
      }
    } finally {
      if (mounted) setState(() => _busyRole = false);
    }
  }

  Future<void> _connectManual({bool resetPinnedKey = false}) async {
    final l10n = AppLocalizations.of(context)!;
    final parsed = _parseAddress(_addressController.text);
    if (parsed == null) {
      setState(() => _addressError = l10n.syncInvalidAddress);
      return;
    }
    setState(() => _addressError = null);
    final controller = ref.read(localSyncControllerProvider);
    if (resetPinnedKey) {
      await controller.reconnectToNewMainPhone(
        host: parsed.$1,
        port: parsed.$2,
      );
    } else {
      await controller.connectToMainPhone(
        host: parsed.$1,
        port: parsed.$2,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final settings = ref.watch(deviceSettingsProvider).valueOrNull;
    final syncStatus = ref.watch(syncStatusProvider).valueOrNull;
    final pendingOutbox = ref.watch(pendingOutboxCountProvider).valueOrNull ?? 0;
    final pairedDevices =
        ref.watch(pairedDevicesProvider).valueOrNull ?? const <PairedDevice>[];
    final discovered = ref.watch(discoveredMainPhonesProvider).valueOrNull ??
        const <DiscoveredMainPhone>[];
    final controller = ref.watch(localSyncControllerProvider);

    final role = settings?.deviceRole ?? 'standalone';
    if (_addressController.text.isEmpty &&
        settings?.pairedMainHost != null &&
        settings!.pairedMainHost!.isNotEmpty) {
      final port = settings.pairedMainPort ?? MainPhoneServer.defaultPort;
      _addressController.text = '${settings.pairedMainHost}:$port';
    }

    return Container(
      key: const ValueKey('local_sync_section'),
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
              const Icon(
                PhosphorIconsRegular.wifiHigh,
                size: 22,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.syncSectionTitle,
                  style: textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          Text(
            l10n.syncRoleDescription,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 10),

          // Role selection chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                key: const ValueKey('sync_role_standalone'),
                label: Text(l10n.syncRoleStandalone),
                selected: role == 'standalone',
                onSelected: _busyRole ? null : (_) => _switchRole('standalone'),
              ),
              ChoiceChip(
                key: const ValueKey('sync_role_main'),
                label: Text(l10n.syncRoleMain),
                selected: role == 'main',
                onSelected: _busyRole ? null : (_) => _switchRole('main'),
              ),
              ChoiceChip(
                key: const ValueKey('sync_role_helper'),
                label: Text(l10n.syncRoleHelper),
                selected: role == 'helper',
                onSelected: _busyRole ? null : (_) => _switchRole('helper'),
              ),
            ],
          ),

          // Main Phone panel
          if (role == 'main') ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.primary),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.syncMainPhoneRunning,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (_localIps.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      l10n.syncMainPhoneAddress(
                        '${_localIps.first}:${controller.server.boundPort ?? MainPhoneServer.defaultPort}',
                      ),
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.syncPairedDevicesTitle,
              style: textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            if (pairedDevices.isEmpty)
              Text(l10n.syncNoPairedDevices, style: textTheme.bodySmall)
            else
              ...pairedDevices.map((dev) {
                final isPending = dev.status == 'pending';
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.border),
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
                            PhosphorIconsRegular.deviceMobile,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              dev.deviceName,
                              style: textTheme.titleSmall,
                            ),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (isPending)
                            FilledButton(
                              onPressed: () =>
                                  controller.server.approveDevice(dev.deviceId),
                              child: Text(l10n.syncAllowAction),
                            ),
                          OutlinedButton.icon(
                            key: ValueKey('remove_paired_${dev.deviceId}'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.danger,
                              side: const BorderSide(
                                color: AppColors.dangerBorder,
                              ),
                            ),
                            onPressed: () => controller.server
                                .removeOrDenyDevice(dev.deviceId),
                            icon: const Icon(
                              PhosphorIconsRegular.trash,
                              size: 16,
                            ),
                            label: Text(l10n.syncRemoveDevice),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
          ],

          // Helper Phone panel
          if (role == 'helper') ...[
            const SizedBox(height: 14),
            _SyncStatusBadge(
              status: syncStatus?.status ?? SyncConnectionStatus.notConnected,
              pendingCount: pendingOutbox,
            ),
            const SizedBox(height: 10),

            // Key mismatch warning banner
            if (syncStatus?.status == SyncConnectionStatus.keyMismatch) ...[
              Container(
                key: const ValueKey('sync_key_mismatch_banner'),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.dangerTint,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.dangerBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.syncKeyMismatchTitle,
                      style: textTheme.titleSmall?.copyWith(
                        color: AppColors.danger,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.syncKeyMismatchBody,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.danger,
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      key: const ValueKey('sync_reconnect_new_main_btn'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        side: const BorderSide(color: AppColors.danger),
                      ),
                      onPressed: () => _connectManual(resetPinnedKey: true),
                      icon: const Icon(
                        PhosphorIconsRegular.arrowsClockwise,
                        size: 18,
                      ),
                      label: Text(l10n.syncReconnectNewMain),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],

            // Sync Now button
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                key: const ValueKey('sync_now_btn'),
                onPressed: () => controller.client.syncNow(),
                icon: const Icon(
                  PhosphorIconsRegular.arrowsClockwise,
                  size: 18,
                ),
                label: Text(l10n.syncNow),
              ),
            ),
            const SizedBox(height: 12),

            // Auto-discovered Main Phones via mDNS
            if (discovered.isEmpty)
              Text(l10n.syncSearchingMain, style: textTheme.bodySmall)
            else
              ...discovered.map((found) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(found.name, style: textTheme.titleSmall),
                      FilledButton(
                        onPressed: () => controller.connectToMainPhone(
                          host: found.host,
                          port: found.port,
                        ),
                        child: Text(l10n.syncConnectAction),
                      ),
                    ],
                  ),
                );
              }),

            // Advanced manual IP:port fallback
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const ValueKey('sync_advanced_toggle'),
                onPressed: () =>
                    setState(() => _showAdvanced = !_showAdvanced),
                icon: Icon(
                  _showAdvanced
                      ? PhosphorIconsRegular.caretUp
                      : PhosphorIconsRegular.caretDown,
                  size: 18,
                ),
                label: Text(l10n.syncAdvancedTitle),
              ),
            ),
            if (_showAdvanced) ...[
              const SizedBox(height: 6),
              TextField(
                key: const ValueKey('sync_manual_address_field'),
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: l10n.syncManualAddress,
                  hintText: '192.168.43.1:45821',
                  errorText: _addressError,
                ),
                onSubmitted: (_) => _connectManual(),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  key: const ValueKey('sync_manual_connect_btn'),
                  onPressed: () => _connectManual(),
                  icon: const Icon(PhosphorIconsRegular.plugsConnected, size: 18),
                  label: Text(l10n.syncConnectAction),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _SyncStatusBadge extends StatelessWidget {
  const _SyncStatusBadge({
    required this.status,
    required this.pendingCount,
  });

  final SyncConnectionStatus status;
  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    final (Color bg, Color border, Color fg, IconData icon, String label) =
        switch (status) {
      SyncConnectionStatus.synced when pendingCount == 0 => (
          AppColors.primaryTint,
          AppColors.primary,
          AppColors.primaryDark,
          PhosphorIconsFill.checkCircle,
          l10n.syncStatusSynced,
        ),
      SyncConnectionStatus.waitingToSync ||
      SyncConnectionStatus.synced when pendingCount > 0 => (
          AppColors.surfaceMuted,
          AppColors.borderStrong,
          AppColors.textPrimary,
          PhosphorIconsRegular.clock,
          l10n.syncStatusWaiting(pendingCount),
        ),
      SyncConnectionStatus.pendingApproval => (
          AppColors.surfaceMuted,
          AppColors.borderStrong,
          AppColors.textPrimary,
          PhosphorIconsRegular.hourglassMedium,
          l10n.syncPendingApprovalStatus,
        ),
      SyncConnectionStatus.rejected => (
          AppColors.dangerTint,
          AppColors.dangerBorder,
          AppColors.danger,
          PhosphorIconsRegular.prohibit,
          l10n.syncRejectedStatus,
        ),
      SyncConnectionStatus.keyMismatch => (
          AppColors.dangerTint,
          AppColors.dangerBorder,
          AppColors.danger,
          PhosphorIconsRegular.warningCircle,
          l10n.syncKeyMismatchTitle,
        ),
      _ => (
          AppColors.surfaceMuted,
          AppColors.border,
          AppColors.textSecondary,
          PhosphorIconsRegular.wifiSlash,
          pendingCount > 0
              ? l10n.syncStatusWaiting(pendingCount)
              : l10n.syncStatusNotConnected,
        ),
    };

    return Container(
      key: const ValueKey('sync_status_badge'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

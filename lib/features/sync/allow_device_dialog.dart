import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../state/sync_provider.dart';
import '../../sync/main_phone_server.dart';

/// Listens for incoming first-time Helper connections on the Main Phone and
/// presents the one-tap "Allow this phone?" dialog with the Helper's name.
class AllowDeviceListener extends ConsumerStatefulWidget {
  const AllowDeviceListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AllowDeviceListener> createState() =>
      _AllowDeviceListenerState();
}

class _AllowDeviceListenerState extends ConsumerState<AllowDeviceListener> {
  StreamSubscription<PendingDeviceRequest>? _sub;
  bool _dialogShowing = false;

  @override
  void initState() {
    super.initState();
    final controller = ref.read(localSyncControllerProvider);
    _sub = controller.server.pendingRequests.listen(_handlePendingRequest);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _handlePendingRequest(PendingDeviceRequest request) async {
    if (!mounted || _dialogShowing) return;
    _dialogShowing = true;
    try {
      final l10n = AppLocalizations.of(context)!;
      final allow = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            title: Row(
              children: [
                const Icon(
                  PhosphorIconsRegular.deviceMobile,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(l10n.syncAllowTitle)),
              ],
            ),
            content: SingleChildScrollView(
              child: Text(l10n.syncAllowBody(request.deviceName)),
            ),
            actions: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                children: [
                  OutlinedButton(
                    key: ValueKey('deny_device_${request.deviceId}'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.dangerBorder),
                    ),
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: Text(l10n.syncDenyAction),
                  ),
                  FilledButton(
                    key: ValueKey('allow_device_${request.deviceId}'),
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    child: Text(l10n.syncAllowAction),
                  ),
                ],
              ),
            ],
          );
        },
      );

      final server = ref.read(localSyncControllerProvider).server;
      if (allow == true) {
        await server.approveDevice(request.deviceId);
      } else {
        await server.removeOrDenyDevice(request.deviceId);
      }
    } finally {
      _dialogShowing = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

import 'dart:io';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';

/// Manages the Android foreground service when this phone is running as the
/// **Main Phone** so Android does not suspend the local sync server in the
/// background. Safe no-op on non-Android platforms and in tests.
class AndroidForegroundSyncService {
  const AndroidForegroundSyncService._();

  static void init() {
    if (!Platform.isAndroid) return;
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'sari_sari_local_sync',
        channelName: 'Sari-Sari Store Local Sync',
        channelDescription:
            'Keeps local family store sync active over Wi-Fi or hotspot.',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        autoRunOnBoot: false,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  static Future<void> start({
    required String title,
    required String text,
  }) async {
    if (!Platform.isAndroid) return;
    try {
      init();
      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.updateService(
          notificationTitle: title,
          notificationText: text,
        );
      } else {
        await FlutterForegroundTask.startService(
          serviceId: 45821,
          notificationTitle: title,
          notificationText: text,
        );
      }
    } catch (_) {
      // Fail gracefully if notification permission wasn't granted yet.
    }
  }

  static Future<void> stop() async {
    if (!Platform.isAndroid) return;
    try {
      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.stopService();
      }
    } catch (_) {
      // Ignore stop failures
    }
  }
}

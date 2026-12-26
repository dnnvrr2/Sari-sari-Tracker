import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/app_database.dart';
import '../data/services/photo_storage_service.dart';
import '../sync/android_foreground_service.dart';
import '../sync/helper_sync_client.dart';
import '../sync/main_phone_server.dart';
import '../sync/mdns_discovery_service.dart';
import 'app_providers.dart';

class LocalSyncController {
  LocalSyncController({
    required AppDatabase db,
    required PhotoStorageService photoStorage,
    this.enablePlatformServices = true,
  })  : _db = db,
        server = MainPhoneServer(db: db, photoStorage: photoStorage),
        client = HelperSyncClient(db: db, photoStorage: photoStorage),
        mdns = MdnsDiscoveryService();

  final AppDatabase _db;
  final bool enablePlatformServices;
  final MainPhoneServer server;
  final HelperSyncClient client;
  final MdnsDiscoveryService mdns;

  /// Automatically resumes Main Phone server or Helper connection on app
  /// startup based on the saved `device_role`.
  Future<void> resumeIfConfigured() async {
    final settings = await (_db.select(_db.deviceSettingsTable)
          ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
        .getSingle();
    if (settings.deviceRole == 'main') {
      await startMainPhoneMode();
    } else if (settings.deviceRole == 'helper') {
      await startHelperDiscoveryAndReconnect();
    }
  }

  /// Switches this device's sync role (`'standalone'`, `'main'`, or `'helper'`).
  Future<void> setDeviceRole(
    String role, {
    String foregroundTitle = 'Sari-Sari Store Sync Active',
    String foregroundBody = 'Ready for family phones on this Wi-Fi.',
  }) async {
    if (role != 'standalone' && role != 'main' && role != 'helper') {
      throw ArgumentError('Invalid role: $role');
    }

    await server.stop();
    await client.disconnect();
    if (enablePlatformServices) {
      await mdns.stopBroadcast();
      await mdns.stopDiscovery();
      await AndroidForegroundSyncService.stop();
    }

    await (_db.update(_db.deviceSettingsTable)
          ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
        .write(DeviceSettingsTableCompanion(deviceRole: Value(role)));

    if (role == 'main') {
      await startMainPhoneMode(
        foregroundTitle: foregroundTitle,
        foregroundBody: foregroundBody,
      );
    } else if (role == 'helper') {
      await startHelperDiscoveryAndReconnect();
    }
  }

  Future<int> startMainPhoneMode({
    String foregroundTitle = 'Sari-Sari Store Sync Active',
    String foregroundBody = 'Ready for family phones on this Wi-Fi.',
  }) async {
    final port = await server.start();
    if (enablePlatformServices) {
      final settings = await (_db.select(_db.deviceSettingsTable)
            ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
          .getSingle();
      final store = await (_db.select(_db.storeProfiles)
            ..where((t) => t.id.equals(AppDatabase.defaultStoreProfileId)))
          .getSingleOrNull();
      await mdns.startBroadcast(
        storeName: store?.storeName ?? '',
        mainDeviceId: settings.deviceId,
        port: port,
      );
      await AndroidForegroundSyncService.start(
        title: foregroundTitle,
        text: foregroundBody,
      );
    }
    return port;
  }

  Future<void> startHelperDiscoveryAndReconnect() async {
    if (enablePlatformServices) {
      await mdns.startDiscovery();
    }
    final settings = await (_db.select(_db.deviceSettingsTable)
          ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
        .getSingle();
    if (settings.pairedMainHost != null &&
        settings.pairedMainHost!.isNotEmpty) {
      await client.connect(
        host: settings.pairedMainHost!,
        port: settings.pairedMainPort ?? MainPhoneServer.defaultPort,
      );
    }
  }

  Future<void> connectToMainPhone({
    required String host,
    required int port,
  }) async {
    await (_db.update(_db.deviceSettingsTable)
          ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
        .write(
      DeviceSettingsTableCompanion(
        deviceRole: const Value('helper'),
        pairedMainHost: Value(host),
        pairedMainPort: Value(port),
      ),
    );
    await client.connect(host: host, port: port);
  }

  Future<void> reconnectToNewMainPhone({
    required String host,
    required int port,
  }) async {
    await client.clearPinnedMainPhone();
    await connectToMainPhone(host: host, port: port);
  }

  Future<void> dispose() async {
    await server.dispose();
    await client.dispose();
    await mdns.dispose();
    if (enablePlatformServices) {
      await AndroidForegroundSyncService.stop();
    }
  }
}

final localSyncControllerProvider = Provider<LocalSyncController>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final photos = ref.watch(photoStorageProvider);
  final controller = LocalSyncController(db: db, photoStorage: photos);
  ref.onDispose(controller.dispose);
  return controller;
});

final syncStatusProvider = StreamProvider<SyncStatusSnapshot>((ref) async* {
  final controller = ref.watch(localSyncControllerProvider);
  yield controller.client.currentStatus;
  yield* controller.client.statusStream;
});

final pairedDevicesProvider = StreamProvider<List<PairedDevice>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.pairedDevices)
        ..where((t) => t.status.isNotValue('removed'))
        ..orderBy([(t) => OrderingTerm.desc(t.lastSeenAt)]))
      .watch();
});

final pendingOutboxCountProvider = StreamProvider<int>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.select(db.syncOutbox).watch().map((rows) => rows.length);
});

final discoveredMainPhonesProvider =
    StreamProvider<List<DiscoveredMainPhone>>((ref) async* {
  final controller = ref.watch(localSyncControllerProvider);
  yield controller.mdns.currentDevices;
  yield* controller.mdns.discoveredDevices;
});

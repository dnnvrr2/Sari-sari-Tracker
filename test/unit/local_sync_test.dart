import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:sari_sari_tracker/core/utils/uuid_utils.dart';
import 'package:sari_sari_tracker/data/db/app_database.dart';
import 'package:sari_sari_tracker/data/models/sale_models.dart';
import 'package:sari_sari_tracker/data/repositories/items_repository.dart';
import 'package:sari_sari_tracker/data/repositories/sales_repository.dart';
import 'package:sari_sari_tracker/data/repositories/settings_repository.dart';
import 'package:sari_sari_tracker/data/services/backup_service.dart';
import 'package:sari_sari_tracker/data/services/photo_storage_service.dart';
import 'package:sari_sari_tracker/sync/helper_sync_client.dart';
import 'package:sari_sari_tracker/sync/main_phone_server.dart';
import 'package:sari_sari_tracker/sync/sync_engine.dart';

class _TestDevice {
  _TestDevice({
    required this.dir,
    required this.db,
    required this.photos,
  });

  final Directory dir;
  final AppDatabase db;
  final PhotoStorageService photos;

  SettingsRepository get settings => SettingsRepository(db);
  ItemsRepository get items => ItemsRepository(db);
  SalesRepository get sales => SalesRepository(db);

  Future<void> close() async {
    await db.close();
    try {
      if (await dir.exists()) await dir.delete(recursive: true);
    } on FileSystemException {
      // Ignore delayed Windows file-handle release on temp dir.
    }
  }
}

Future<_TestDevice> _createDevice({
  required String name,
  required String role,
  String languageCode = 'en',
  double textScale = 1.0,
}) async {
  final dir = await Directory.systemTemp.createTemp('sari_sync_${name}_');
  final db = AppDatabase.forFile(File(p.join(dir.path, 'store.sqlite')));
  await db.ensureInitialized(defaultDeviceName: name);
  final settingsRepo = SettingsRepository(db);
  await settingsRepo.updateLanguage(languageCode);
  await settingsRepo.updateDisplayOptions(textScale: textScale);
  await (db.update(db.deviceSettingsTable)
        ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
      .write(DeviceSettingsTableCompanion(deviceRole: Value(role)));
  return _TestDevice(
    dir: dir,
    db: db,
    photos: PhotoStorageService(baseDirectory: dir),
  );
}

Future<void> _waitUntil(
  Future<bool> Function() condition, {
  Duration timeout = const Duration(seconds: 6),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    if (await condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 40));
  }
  throw StateError('Timed out waiting for sync condition.');
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test(
      'two disconnected devices selling the same item keep both sales, stock goes negative, store name syncs, display/language stay per device',
      () async {
    final mainDev = await _createDevice(
      name: 'MainPhone',
      role: 'main',
      languageCode: 'ceb',
      textScale: 1.40,
    );
    final helperDev = await _createDevice(
      name: 'HelperPhone',
      role: 'helper',
      languageCode: 'en',
      textScale: 0.90,
    );
    final server = MainPhoneServer(db: mainDev.db, photoStorage: mainDev.photos);
    final client = HelperSyncClient(
      db: helperDev.db,
      photoStorage: helperDev.photos,
      autoReconnect: false,
    );

    try {
      await mainDev.settings.updateStoreName('Tindahan ni Nanay');
      final coke = await mainDev.items.createItem(
        name: 'Coke Mismo',
        categoryId: UuidUtils.builtInCategoryId('drinks'),
        sellingPriceCentavos: 2000,
        initialStockPieces: 5,
      );

      final port = await server.start(
        address: InternetAddress.loopbackIPv4,
        port: 0,
      );

      // Helper connects -> Main Phone receives pending request -> 1-tap Allow
      final pendingFuture = server.pendingRequests.first;
      await client.connect(host: '127.0.0.1', port: port);
      final req = await pendingFuture;
      expect(req.deviceName, 'HelperPhone');
      await server.approveDevice(req.deviceId);

      // Wait until Helper pulls initial snapshot (5 pcs + store name)
      await _waitUntil(() async {
        final item = await helperDev.items.getItemWithStock(coke.id);
        return item != null && item.stockPieces == 5;
      });
      expect((await helperDev.settings.getStoreProfile()).storeName,
          'Tindahan ni Nanay');

      // Language & display settings remain strictly per-device!
      final helperSettings = await helperDev.settings.getDeviceSettings();
      expect(helperSettings.languageCode, 'en');
      expect(helperSettings.textScale, closeTo(0.90, 0.01));

      // Helper disconnects to work offline
      await client.disconnect();

      // Main sells 3 pcs while Helper is offline (Main stock = 2)
      await mainDev.sales.recordSale(
        lines: [
          SaleLineInput(
            itemId: coke.id,
            unitType: SaleUnitType.piece,
            quantity: 3,
          ),
        ],
      );

      // Helper sells 4 pcs while offline (Helper local stock = 1, queued in outbox)
      await helperDev.sales.recordSale(
        lines: [
          SaleLineInput(
            itemId: coke.id,
            unitType: SaleUnitType.piece,
            quantity: 4,
          ),
        ],
      );
      expect((await helperDev.db.select(helperDev.db.syncOutbox).get()).length,
          1);

      // Helper reconnects -> auto-authenticated with pinned keys -> syncs both ways
      await client.connect(host: '127.0.0.1', port: port);
      await _waitUntil(() async {
        final mStock = await mainDev.items.computeStockPieces(coke.id);
        final hStock = await helperDev.items.computeStockPieces(coke.id);
        final outbox = await helperDev.db.select(helperDev.db.syncOutbox).get();
        return mStock == -2 && hStock == -2 && outbox.isEmpty;
      });

      // Both sales preserved on both devices and negative stock flagged
      expect((await mainDev.db.select(mainDev.db.sales).get()).length, 2);
      expect((await helperDev.db.select(helperDev.db.sales).get()).length, 2);
      expect((await mainDev.items.getItemWithStock(coke.id))!.isNegativeStock,
          isTrue);
      expect((await helperDev.items.getItemWithStock(coke.id))!.isNegativeStock,
          isTrue);
    } finally {
      await client.dispose();
      await server.dispose();
      await mainDev.close();
      await helperDev.close();
    }
  });

  test('interrupted sync and repeated sync never lose or duplicate records',
      () async {
    final mainDev = await _createDevice(name: 'MainInt', role: 'main');
    final helperDev = await _createDevice(name: 'HelperInt', role: 'helper');
    final server = MainPhoneServer(db: mainDev.db, photoStorage: mainDev.photos);
    final client = HelperSyncClient(
      db: helperDev.db,
      photoStorage: helperDev.photos,
      autoReconnect: false,
    );

    try {
      final item = await mainDev.items.createItem(
        name: 'Sardinas',
        categoryId: UuidUtils.builtInCategoryId('canned_goods'),
        sellingPriceCentavos: 2500,
        initialStockPieces: 20,
      );

      final port = await server.start(
        address: InternetAddress.loopbackIPv4,
        port: 0,
      );

      final pending = server.pendingRequests.first;
      await client.connect(host: '127.0.0.1', port: port);
      await server.approveDevice((await pending).deviceId);
      await _waitUntil(() async =>
          (await helperDev.items.getItemWithStock(item.id)) != null);

      // Disconnect, queue two offline sales, then simulate abrupt disconnect
      await client.disconnect();
      final sale1 = await helperDev.sales.recordSale(
        lines: [
          SaleLineInput(
            itemId: item.id,
            unitType: SaleUnitType.piece,
            quantity: 2,
          ),
        ],
      );
      final sale2 = await helperDev.sales.recordSale(
        lines: [
          SaleLineInput(
            itemId: item.id,
            unitType: SaleUnitType.piece,
            quantity: 3,
          ),
        ],
      );

      // Snapshot the raw outbox payloads to test explicit repeated replay too
      final queuedRows =
          await helperDev.db.select(helperDev.db.syncOutbox).get();
      expect(queuedRows.length, 2);

      // Connect and immediately drop connection to simulate mid-sync interruption
      await client.connect(host: '127.0.0.1', port: port);
      await server.dropAllConnectionsForTest();
      await Future<void>.delayed(const Duration(milliseconds: 120));

      // Reconnect cleanly and run Sync Now repeatedly
      await client.connect(host: '127.0.0.1', port: port);
      await _waitUntil(() async {
        final outbox = await helperDev.db.select(helperDev.db.syncOutbox).get();
        final mSales = await mainDev.db.select(mainDev.db.sales).get();
        return outbox.isEmpty && mSales.length == 2;
      });

      // Trigger repeated syncs AND replay same mutations directly on SyncEngine
      await client.syncNow();
      await client.waitForIdle();
      await client.syncNow();
      await client.waitForIdle();

      final helperId = (await helperDev.settings.getDeviceSettings()).deviceId;
      for (final row in queuedRows) {
        await SyncEngine.applyMutationOnMain(
          db: mainDev.db,
          mutationId: row.mutationId,
          entityType: row.entityType,
          entityId: row.entityId,
          payload: jsonDecode(row.payloadJson) as Map<String, dynamic>,
          originDeviceId: helperId,
        );
      }

      // Strictly 2 sales, 2 sale_items, stock = 20 - 2 - 3 = 15 (zero duplicates!)
      expect((await mainDev.db.select(mainDev.db.sales).get()).length, 2);
      expect((await helperDev.db.select(helperDev.db.sales).get()).length, 2);
      expect(await mainDev.items.computeStockPieces(item.id), 15);
      expect(await helperDev.items.computeStockPieces(item.id), 15);
      expect(sale1.sale.id, isNot(equals(sale2.sale.id)));
    } finally {
      await client.dispose();
      await server.dispose();
      await mainDev.close();
      await helperDev.close();
    }
  });

  test(
      'edit vs delete: delete always wins even after newer offline edit, offline sale of deleted item is still saved, and Main Phone can restore',
      () async {
    final mainDev = await _createDevice(name: 'MainDel', role: 'main');
    final helperDev = await _createDevice(name: 'HelperDel', role: 'helper');
    final server = MainPhoneServer(db: mainDev.db, photoStorage: mainDev.photos);
    final client = HelperSyncClient(
      db: helperDev.db,
      photoStorage: helperDev.photos,
      autoReconnect: false,
    );

    try {
      final biscuit = await mainDev.items.createItem(
        name: 'SkyFlakes',
        categoryId: UuidUtils.builtInCategoryId('snacks'),
        sellingPriceCentavos: 800,
        initialStockPieces: 10,
      );

      final port = await server.start(
        address: InternetAddress.loopbackIPv4,
        port: 0,
      );
      final pending = server.pendingRequests.first;
      await client.connect(host: '127.0.0.1', port: port);
      await server.approveDevice((await pending).deviceId);
      await _waitUntil(() async =>
          (await helperDev.items.getItemWithStock(biscuit.id)) != null);

      // Helper goes offline
      await client.disconnect();

      // T1: Main Phone deletes SkyFlakes
      await mainDev.items.softDeleteItem(biscuit.id);
      await Future<void>.delayed(const Duration(milliseconds: 30));

      // T2 (AFTER delete): Helper edits SkyFlakes AND sells 2 pieces offline
      await helperDev.items.updateItem(
        itemId: biscuit.id,
        name: 'SkyFlakes Edited Offline',
        categoryId: UuidUtils.builtInCategoryId('snacks'),
        sellingPriceCentavos: 1000,
      );
      final offlineSale = await helperDev.sales.recordSale(
        lines: [
          SaleLineInput(
            itemId: biscuit.id,
            unitType: SaleUnitType.piece,
            quantity: 2,
          ),
        ],
      );

      // Helper reconnects -> syncs
      await client.connect(host: '127.0.0.1', port: port);
      await _waitUntil(() async {
        final outbox = await helperDev.db.select(helperDev.db.syncOutbox).get();
        final hItem = await helperDev.items.getItemWithStock(biscuit.id);
        final mSale = await mainDev.sales.getSaleWithItems(offlineSale.sale.id);
        return outbox.isEmpty &&
            hItem != null &&
            hItem.item.isDeleted &&
            mSale != null;
      });

      // Delete ALWAYS wins on both devices (no resurrection, name unchanged)
      final mainAfter = await mainDev.items.getItemWithStock(biscuit.id);
      final helperAfter = await helperDev.items.getItemWithStock(biscuit.id);
      expect(mainAfter!.item.isDeleted, isTrue);
      expect(helperAfter!.item.isDeleted, isTrue);
      expect(mainAfter.name, 'SkyFlakes');

      // Offline sale of deleted item IS STILL SAVED and deducted stock (10 - 2 = 8)
      expect(mainAfter.stockPieces, 8);
      expect(helperAfter.stockPieces, 8);

      // Main Phone restores the deleted item -> syncs to Helper
      await mainDev.items.restoreDeletedItem(biscuit.id);
      await _waitUntil(() async {
        final hItem = await helperDev.items.getItemWithStock(biscuit.id);
        return hItem != null && !hItem.item.isDeleted;
      });
      expect((await helperDev.items.getItemWithStock(biscuit.id))!.item.isDeleted,
          isFalse);
    } finally {
      await client.dispose();
      await server.dispose();
      await mainDev.close();
      await helperDev.close();
    }
  });

  test(
      'rejects unapproved devices, removed devices, changed Helper keys, and changed Main Phone keys unless explicitly reconnected',
      () async {
    final mainDev1 = await _createDevice(name: 'MainOne', role: 'main');
    final mainDev2 = await _createDevice(name: 'MainTwo', role: 'main');
    final helperGood = await _createDevice(name: 'HelperGood', role: 'helper');
    final helperBad = await _createDevice(name: 'HelperBad', role: 'helper');

    final server1 =
        MainPhoneServer(db: mainDev1.db, photoStorage: mainDev1.photos);
    final server2 =
        MainPhoneServer(db: mainDev2.db, photoStorage: mainDev2.photos);
    final clientGood = HelperSyncClient(
      db: helperGood.db,
      photoStorage: helperGood.photos,
      autoReconnect: false,
    );
    final clientBad = HelperSyncClient(
      db: helperBad.db,
      photoStorage: helperBad.photos,
      autoReconnect: false,
    );

    try {
      await mainDev1.items.createItem(
        name: 'Secret Price Item',
        categoryId: UuidUtils.builtInCategoryId('other'),
        sellingPriceCentavos: 5000,
        initialStockPieces: 10,
      );

      final port1 = await server1.start(
        address: InternetAddress.loopbackIPv4,
        port: 0,
      );

      // 1. Unapproved HelperBad is denied -> receives ZERO items
      final badReqFuture = server1.pendingRequests.first;
      await clientBad.connect(host: '127.0.0.1', port: port1);
      final badReq = await badReqFuture;
      await server1.removeOrDenyDevice(badReq.deviceId);
      await _waitUntil(
        () async =>
            clientBad.currentStatus.status == SyncConnectionStatus.rejected,
      );
      expect(await helperBad.items.getActiveItemsWithStock(), isEmpty);

      // 2. Approve HelperGood -> pins MainOne's public key
      final goodReqFuture = server1.pendingRequests.first;
      await clientGood.connect(host: '127.0.0.1', port: port1);
      final goodReq = await goodReqFuture;
      await server1.approveDevice(goodReq.deviceId);
      await _waitUntil(() async =>
          (await helperGood.items.getActiveItemsWithStock()).length == 1);

      final pinnedKey =
          (await helperGood.settings.getDeviceSettings()).pairedMainPublicKey;
      final main1Key =
          (await mainDev1.settings.getDeviceSettings()).identityPublicKey;
      expect(pinnedKey, main1Key);

      // 3. HelperGood connects to MainTwo (DIFFERENT Ed25519 key) -> MUST REFUSE!
      await clientGood.disconnect();
      final port2 = await server2.start(
        address: InternetAddress.loopbackIPv4,
        port: 0,
      );
      await clientGood.connect(host: '127.0.0.1', port: port2);
      await _waitUntil(
        () async =>
            clientGood.currentStatus.status == SyncConnectionStatus.keyMismatch,
      );

      // 4. User explicitly chooses "Reconnect to new Main Phone" -> clears pin & succeeds
      await clientGood.clearPinnedMainPhone();
      final newMainReqFuture = server2.pendingRequests.first;
      await clientGood.connect(host: '127.0.0.1', port: port2);
      final newMainReq = await newMainReqFuture;
      await server2.approveDevice(newMainReq.deviceId);
      await _waitUntil(
        () async =>
            clientGood.currentStatus.status == SyncConnectionStatus.synced,
      );

      // 5. Changed Helper key rejected by Main Phone!
      // Swap HelperGood's keypair while keeping the same deviceId and try connecting to Server1
      await clientGood.disconnect();
      await clientGood.clearPinnedMainPhone();
      final forgedKeyPair = await Ed25519().newKeyPair();
      final forgedPub = base64Encode(
        (await forgedKeyPair.extractPublicKey()).bytes,
      );
      final forgedPriv = base64Encode(
        await forgedKeyPair.extractPrivateKeyBytes(),
      );
      await (helperGood.db.update(helperGood.db.deviceSettingsTable)
            ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
          .write(
        DeviceSettingsTableCompanion(
          identityPublicKey: Value(forgedPub),
          identityPrivateKey: Value(forgedPriv),
        ),
      );
      await clientGood.connect(host: '127.0.0.1', port: port1);
      await _waitUntil(
        () async =>
            clientGood.currentStatus.status == SyncConnectionStatus.rejected,
      );
    } finally {
      await clientGood.dispose();
      await clientBad.dispose();
      await server1.dispose();
      await server2.dispose();
      await mainDev1.close();
      await mainDev2.close();
      await helperGood.close();
      await helperBad.close();
    }
  });

  test('post-restore new sync_epoch_id makes Helper sync fresh with photos and discard pre-restore data',
      () async {
    final mainDev = await _createDevice(name: 'MainRestore', role: 'main');
    final helperDev = await _createDevice(name: 'HelperRestore', role: 'helper');
    final server = MainPhoneServer(db: mainDev.db, photoStorage: mainDev.photos);
    final client = HelperSyncClient(
      db: helperDev.db,
      photoStorage: helperDev.photos,
      autoReconnect: false,
    );

    try {
      // Create Item 1 with a real photo and back it up
      final rawImg = img.Image(width: 120, height: 120);
      img.fill(rawImg, color: img.ColorRgb8(0x1B, 0x5E, 0x3A));
      final savedPhoto = await mainDev.photos.saveCompressedPhoto(
        Uint8List.fromList(img.encodePng(rawImg)),
      );
      final item1 = await mainDev.items.createItem(
        name: 'Coffee With Photo',
        categoryId: UuidUtils.builtInCategoryId('coffee_milk'),
        sellingPriceCentavos: 1000,
        photoPath: savedPhoto.relativePath,
        photoHash: savedPhoto.sha256Hash,
        initialStockPieces: 12,
      );

      final backupZip = File(p.join(mainDev.dir.path, 'backup.zip'));
      const backupService = BackupService();
      await backupService.exportBackupToFile(
        db: mainDev.db,
        photoStorage: mainDev.photos,
        targetFile: backupZip,
      );

      // Add Item 2 AFTER the backup
      final item2 = await mainDev.items.createItem(
        name: 'Post-Backup Item',
        categoryId: UuidUtils.builtInCategoryId('snacks'),
        sellingPriceCentavos: 500,
        initialStockPieces: 5,
      );

      final port = await server.start(
        address: InternetAddress.loopbackIPv4,
        port: 0,
      );
      final pending = server.pendingRequests.first;
      await client.connect(host: '127.0.0.1', port: port);
      await server.approveDevice((await pending).deviceId);

      // Helper receives both items AND Item 1's photo file
      await _waitUntil(() async {
        final items = await helperDev.items.getActiveItemsWithStock();
        final hasPhoto = await helperDev.photos.exists(savedPhoto.relativePath);
        return items.length == 2 && hasPhoto;
      });

      // Helper goes offline and creates stale Item 3
      await client.disconnect();
      await helperDev.items.createItem(
        name: 'Stale Offline Helper Item',
        categoryId: UuidUtils.builtInCategoryId('other'),
        sellingPriceCentavos: 300,
        initialStockPieces: 4,
      );

      // Main Phone restores the earlier backup (regenerates sync_epoch_id)
      final newEpoch = await backupService.restoreBackupFromFile(
        db: mainDev.db,
        photoStorage: mainDev.photos,
        zipFile: backupZip,
      );
      await server.notifyEpochChanged(newEpoch);

      // Helper reconnects -> detects epoch change -> wipes stale data -> syncs fresh!
      await client.connect(host: '127.0.0.1', port: port);
      await _waitUntil(() async {
        final items = await helperDev.items.getActiveItemsWithStock();
        final hSettings = await helperDev.settings.getDeviceSettings();
        return hSettings.syncEpochId == newEpoch && items.length == 1;
      });

      final helperItems = await helperDev.items.getActiveItemsWithStock();
      expect(helperItems.single.id, item1.id);
      expect(helperItems.any((i) => i.id == item2.id), isFalse);
      expect(
        await helperDev.photos.exists(savedPhoto.relativePath),
        isTrue,
      );
    } finally {
      await client.dispose();
      await server.dispose();
      await mainDev.close();
      await helperDev.close();
    }
  });
}

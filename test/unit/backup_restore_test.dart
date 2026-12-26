import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:sari_sari_tracker/core/utils/uuid_utils.dart';
import 'package:sari_sari_tracker/data/db/app_database.dart';
import 'package:sari_sari_tracker/data/models/sale_models.dart';
import 'package:sari_sari_tracker/data/repositories/categories_repository.dart';
import 'package:sari_sari_tracker/data/repositories/items_repository.dart';
import 'package:sari_sari_tracker/data/repositories/sales_repository.dart';
import 'package:sari_sari_tracker/data/repositories/settings_repository.dart';
import 'package:sari_sari_tracker/data/services/backup_service.dart';
import 'package:sari_sari_tracker/data/services/photo_storage_service.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test(
      'backs up data, settings, and photos to one zip and restores cleanly onto a fresh device with new sync_epoch_id',
      () async {
    final deviceADir =
        await Directory.systemTemp.createTemp('sari_backup_devA_');
    final deviceBDir =
        await Directory.systemTemp.createTemp('sari_backup_devB_');
    final backupZip = File(p.join(deviceADir.path, 'store_backup.zip'));

    final dbA = AppDatabase.forFile(File(p.join(deviceADir.path, 'a.sqlite')));
    final dbB = AppDatabase.forFile(File(p.join(deviceBDir.path, 'b.sqlite')));

    try {
      // --- Device A: populate store, custom category, photo item, sale, display settings ---
      await dbA.ensureInitialized(defaultDeviceName: 'Old Main Phone');
      final photosA = PhotoStorageService(baseDirectory: deviceADir);
      final settingsA = SettingsRepository(dbA);
      final categoriesA = CategoriesRepository(dbA);
      final itemsA = ItemsRepository(dbA);
      final salesA = SalesRepository(dbA);

      await settingsA.updateStoreName('Tindahan ni Ate Nena');
      await settingsA.updateLanguage('ceb');
      await settingsA.updateDisplayOptions(
        textScale: 1.4,
        itemViewMode: 'list',
        itemCardSize: 'large',
        salePanelSide: 'left',
      );

      // Save a real compressed photo
      final sampleImg = img.Image(width: 200, height: 200);
      img.fill(sampleImg, color: img.ColorRgb8(0x1B, 0x5E, 0x3A));
      final savedPhoto = await photosA.saveCompressedPhoto(
        Uint8List.fromList(img.encodePng(sampleImg)),
      );
      final originalPhotoBytes =
          await photosA.resolveFile(savedPhoto.relativePath)!.readAsBytes();

      final customCat = await categoriesA.createCustomCategory(
        name: 'Frozen',
        iconKey: 'ice_cream',
      );
      final item = await itemsA.createItem(
        name: 'Ice Candy',
        categoryId: customCat.id,
        sellingPriceCentavos: 500,
        costPriceCentavos: 250,
        photoPath: savedPhoto.relativePath,
        photoHash: savedPhoto.sha256Hash,
        initialStockPieces: 30,
      );
      final sale = await salesA.recordSale(
        lines: [
          SaleLineInput(
            itemId: item.id,
            unitType: SaleUnitType.piece,
            quantity: 4,
          ),
        ],
      );

      // Export single backup zip
      const backupService = BackupService();
      await backupService.exportBackupToFile(
        db: dbA,
        photoStorage: photosA,
        targetFile: backupZip,
      );
      expect(await backupZip.exists(), isTrue);

      final preview = await backupService.inspectBackupFile(backupZip);
      expect(preview.storeName, 'Tindahan ni Ate Nena');
      expect(preview.itemCount, 1);
      expect(preview.saleCount, 1);
      expect(preview.photoCount, 1);

      // --- Device B: completely fresh device (different directory & device_id) ---
      final initialB =
          await dbB.ensureInitialized(defaultDeviceName: 'New Main Phone');
      final photosB = PhotoStorageService(baseDirectory: deviceBDir);
      final oldEpochB = initialB.syncEpochId;

      final newEpochB = await backupService.restoreBackupFromFile(
        db: dbB,
        photoStorage: photosB,
        zipFile: backupZip,
      );

      // Epoch regenerated so connected helpers will sync fresh
      expect(newEpochB, isNot(equals(oldEpochB)));

      // Device B keeps its own identity keys while restoring store, settings, and photos
      final settingsB = await SettingsRepository(dbB).getDeviceSettings();
      expect(settingsB.deviceId, initialB.deviceId);
      expect(settingsB.identityPublicKey, initialB.identityPublicKey);
      expect(settingsB.syncEpochId, newEpochB);
      expect(settingsB.languageCode, 'ceb');
      expect(settingsB.textScale, closeTo(1.4, 0.01));
      expect(settingsB.itemViewMode, 'list');
      expect(settingsB.salePanelSide, 'left');

      final storeB = await SettingsRepository(dbB).getStoreProfile();
      expect(storeB.storeName, 'Tindahan ni Ate Nena');

      final restoredItem = await ItemsRepository(dbB).getItemWithStock(item.id);
      expect(restoredItem, isNotNull);
      expect(restoredItem!.name, 'Ice Candy');
      expect(restoredItem.stockPieces, 26); // 30 - 4

      final restoredSale =
          await SalesRepository(dbB).getSaleWithItems(sale.sale.id);
      expect(restoredSale, isNotNull);
      expect(restoredSale!.sale.totalCentavos, 2000);

      // Restored photo file exists on Device B with identical bytes
      final restoredPhotoFile = photosB.resolveFile(savedPhoto.relativePath);
      expect(restoredPhotoFile, isNotNull);
      expect(await restoredPhotoFile!.exists(), isTrue);
      expect(await restoredPhotoFile.readAsBytes(), originalPhotoBytes);

      // --- Verify Helper device is strictly blocked from restoring ---
      await (dbB.update(dbB.deviceSettingsTable)
            ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
          .write(const DeviceSettingsTableCompanion(deviceRole: Value('helper')));

      expect(
        () => backupService.restoreBackupFromFile(
          db: dbB,
          photoStorage: photosB,
          zipFile: backupZip,
        ),
        throwsA(isA<RestoreNotAllowedOnHelperException>()),
      );

      // Verify corrupted file is rejected cleanly
      final badZip = File(p.join(deviceBDir.path, 'bad.zip'));
      await badZip.writeAsString('not a zip file');
      expect(
        () => backupService.inspectBackupFile(badZip),
        throwsA(isA<InvalidBackupException>()),
      );
      expect(UuidUtils.builtInCategoryId('drinks'), isNotEmpty);
    } finally {
      await dbA.close();
      await dbB.close();
      for (final dir in [deviceADir, deviceBDir]) {
        try {
          if (await dir.exists()) await dir.delete(recursive: true);
        } on FileSystemException {
          // Windows SQLite file handles can release slightly asynchronously.
        }
      }
    }
  });
}

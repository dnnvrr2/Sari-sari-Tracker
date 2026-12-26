import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/utils/date_format.dart';
import '../../core/utils/uuid_utils.dart';
import '../db/app_database.dart';
import 'photo_storage_service.dart';

class RestoreNotAllowedOnHelperException implements Exception {
  const RestoreNotAllowedOnHelperException();
}

class InvalidBackupException implements Exception {
  const InvalidBackupException(this.reason);
  final String reason;
  @override
  String toString() => reason;
}

class BackupPreview {
  const BackupPreview({
    required this.createdAt,
    required this.storeName,
    required this.itemCount,
    required this.saleCount,
    required this.photoCount,
  });

  final DateTime createdAt;
  final String storeName;
  final int itemCount;
  final int saleCount;
  final int photoCount;
}

/// Handles single-file `.zip` backup and validated atomic restore containing
/// the SQLite database snapshot, compressed photos, and settings.
///
/// Restore is allowed ONLY on the Main Phone or a standalone (unconnected)
/// device, and regenerates `sync_epoch_id` so connected family Helpers wipe
/// stale records and pull a fresh copy of the restored store.
class BackupService {
  const BackupService();

  static const int backupFormatVersion = 1;
  static const String manifestFileName = 'manifest.json';
  static const String databaseEntryName = 'database.sqlite';

  /// Exports database, photos, and settings to a single `.zip` at [targetFile].
  Future<File> exportBackupToFile({
    required AppDatabase db,
    required PhotoStorageService photoStorage,
    required File targetFile,
  }) async {
    final tempDir = await Directory.systemTemp.createTemp('sari_backup_out_');
    try {
      final snapshotFile = File(p.join(tempDir.path, databaseEntryName));
      await db.exportSnapshotToFile(snapshotFile);

      final store = await (db.select(db.storeProfiles)
            ..where((t) => t.id.equals(AppDatabase.defaultStoreProfileId)))
          .getSingleOrNull();
      final itemCount = (await db.select(db.items).get())
          .where((i) => !i.isDeleted)
          .length;
      final saleCount = (await db.select(db.sales).get()).length;

      final archive = Archive();

      // 1. Add consistent SQLite snapshot
      final dbBytes = await snapshotFile.readAsBytes();
      archive.addFile(ArchiveFile(databaseEntryName, dbBytes.length, dbBytes));

      // 2. Add all photos under photos/
      var photoCount = 0;
      final photosDir = photoStorage.photosDirectory;
      if (await photosDir.exists()) {
        await for (final entity in photosDir.list()) {
          if (entity is File) {
            final bytes = await entity.readAsBytes();
            final entryName =
                '${PhotoStorageService.photosFolderName}/${p.basename(entity.path)}';
            archive.addFile(ArchiveFile(entryName, bytes.length, bytes));
            photoCount++;
          }
        }
      }

      // 3. Add manifest.json
      final nowUtc = DateTime.now().toUtc();
      final manifestMap = <String, Object?>{
        'format_version': backupFormatVersion,
        'schema_version': db.schemaVersion,
        'created_at': nowUtc.toIso8601String(),
        'store_name': store?.storeName ?? '',
        'item_count': itemCount,
        'sale_count': saleCount,
        'photo_count': photoCount,
      };
      final manifestBytes = utf8.encode(
        const JsonEncoder.withIndent('  ').convert(manifestMap),
      );
      archive.addFile(
        ArchiveFile(manifestFileName, manifestBytes.length, manifestBytes),
      );

      final zipBytes = ZipEncoder().encode(archive);
      await targetFile.parent.create(recursive: true);
      await targetFile.writeAsBytes(zipBytes, flush: true);

      // Record last backup timestamp
      await (db.update(db.deviceSettingsTable)
            ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
          .write(
        DeviceSettingsTableCompanion(
          lastBackupAt: Value(nowUtc.millisecondsSinceEpoch),
        ),
      );

      return targetFile;
    } finally {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    }
  }

  /// Validates a backup `.zip` file and returns summary info for confirmation.
  Future<BackupPreview> inspectBackupFile(File zipFile) async {
    if (!await zipFile.exists()) {
      throw const InvalidBackupException('Backup file not found.');
    }

    final bytes = await zipFile.readAsBytes();
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw const InvalidBackupException('File is not a valid ZIP archive.');
    }

    ArchiveFile? manifestEntry;
    ArchiveFile? dbEntry;
    var photoCount = 0;

    for (final file in archive.files) {
      if (!file.isFile) continue;
      final name = file.name.replaceAll('\\', '/');
      if (name == manifestFileName) {
        manifestEntry = file;
      } else if (name == databaseEntryName) {
        dbEntry = file;
      } else if (name.startsWith('${PhotoStorageService.photosFolderName}/') &&
          !name.contains('..')) {
        photoCount++;
      }
    }

    if (manifestEntry == null || dbEntry == null) {
      throw const InvalidBackupException(
        'Backup is missing manifest or database.',
      );
    }

    // Verify SQLite magic header ("SQLite format 3\0")
    final dbBytes = dbEntry.content as List<int>;
    const sqliteMagic = 'SQLite format 3\x00';
    if (dbBytes.length < 16 ||
        utf8.decode(dbBytes.sublist(0, 16), allowMalformed: true) !=
            sqliteMagic) {
      throw const InvalidBackupException('Database inside backup is invalid.');
    }

    final Map<String, dynamic> manifest;
    try {
      manifest = jsonDecode(
        utf8.decode(manifestEntry.content as List<int>),
      ) as Map<String, dynamic>;
    } catch (_) {
      throw const InvalidBackupException('Backup manifest is corrupted.');
    }

    final createdAtStr = manifest['created_at'] as String?;
    final createdAt = createdAtStr != null
        ? (DateTime.tryParse(createdAtStr) ?? DateTime.now().toUtc())
        : DateTime.now().toUtc();

    return BackupPreview(
      createdAt: createdAt,
      storeName: (manifest['store_name'] as String?) ?? '',
      itemCount: (manifest['item_count'] as num?)?.toInt() ?? 0,
      saleCount: (manifest['sale_count'] as num?)?.toInt() ?? 0,
      photoCount: (manifest['photo_count'] as num?)?.toInt() ?? photoCount,
    );
  }

  /// Restores data, photos, and settings from [zipFile] into the live [db] and
  /// [photoStorage] atomically.
  ///
  /// - Throws [RestoreNotAllowedOnHelperException] if this device is a Helper.
  /// - Preserves this device's own `device_id`, cryptographic identity keys,
  ///   `device_role`, and `paired_devices`.
  /// - Generates a brand-new `sync_epoch_id` so connected Helpers detect the
  ///   restore and sync fresh cleanly.
  Future<String> restoreBackupFromFile({
    required AppDatabase db,
    required PhotoStorageService photoStorage,
    required File zipFile,
  }) async {
    final currentSettings = await (db.select(db.deviceSettingsTable)
          ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
        .getSingle();

    if (currentSettings.deviceRole == 'helper') {
      throw const RestoreNotAllowedOnHelperException();
    }

    // Validate before touching any live state
    await inspectBackupFile(zipFile);

    final tempDir = await Directory.systemTemp.createTemp('sari_backup_in_');
    AppDatabase? stagedDb;

    try {
      final archive = ZipDecoder().decodeBytes(await zipFile.readAsBytes());
      final stagedDbFile = File(p.join(tempDir.path, databaseEntryName));
      final stagedPhotosDir = Directory(
        p.join(tempDir.path, PhotoStorageService.photosFolderName),
      );
      await stagedPhotosDir.create(recursive: true);

      for (final file in archive.files) {
        if (!file.isFile) continue;
        final name = file.name.replaceAll('\\', '/');
        if (name == databaseEntryName) {
          await stagedDbFile.writeAsBytes(
            file.content as List<int>,
            flush: true,
          );
        } else if (name.startsWith('${PhotoStorageService.photosFolderName}/')) {
          final baseName = p.basename(name);
          if (baseName.isNotEmpty &&
              !baseName.contains('..') &&
              !baseName.contains('/') &&
              !baseName.contains('\\')) {
            final outPhoto = File(p.join(stagedPhotosDir.path, baseName));
            await outPhoto.writeAsBytes(file.content as List<int>, flush: true);
          }
        }
      }

      // Read all rows from the staged SQLite database
      stagedDb = AppDatabase.forFile(stagedDbFile);
      final restoredProfiles = await stagedDb.select(stagedDb.storeProfiles).get();
      final restoredCategories = await stagedDb.select(stagedDb.categories).get();
      final restoredItems = await stagedDb.select(stagedDb.items).get();
      final restoredSales = await stagedDb.select(stagedDb.sales).get();
      final restoredSaleItems = await stagedDb.select(stagedDb.saleItems).get();
      final restoredMovements =
          await stagedDb.select(stagedDb.stockMovements).get();
      final restoredDeviceSettings = await (stagedDb.select(
        stagedDb.deviceSettingsTable,
      )..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
          .getSingleOrNull();
      await stagedDb.close();
      stagedDb = null;

      final newEpochId = UuidUtils.newId();

      // Atomic SQLite transaction replacing store data and restoring preferences
      await db.transaction(() async {
        // Delete in FK-safe order
        await db.delete(db.stockMovements).go();
        await db.delete(db.saleItems).go();
        await db.delete(db.sales).go();
        await db.delete(db.items).go();
        await db.delete(db.categories).go();
        await db.delete(db.storeProfiles).go();
        await db.delete(db.syncOutbox).go();
        await db.delete(db.syncEvents).go();

        await db.batch((b) {
          for (final row in restoredProfiles) {
            b.insert(db.storeProfiles, row.copyWith(serverSeq: 0));
          }
          for (final row in restoredCategories) {
            b.insert(db.categories, row.copyWith(serverSeq: 0));
          }
          for (final row in restoredItems) {
            b.insert(db.items, row.copyWith(serverSeq: 0));
          }
          for (final row in restoredSales) {
            b.insert(db.sales, row.copyWith(serverSeq: 0));
          }
          for (final row in restoredSaleItems) {
            b.insert(db.saleItems, row);
          }
          for (final row in restoredMovements) {
            b.insert(db.stockMovements, row.copyWith(serverSeq: 0));
          }
        });

        // Apply restored display & language settings while preserving this
        // device's own identity, role, and paired_devices + fresh sync_epoch_id
        await (db.update(db.deviceSettingsTable)
              ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
            .write(
          DeviceSettingsTableCompanion(
            syncEpochId: Value(newEpochId),
            lastSyncedServerSeq: const Value(0),
            languageCode: restoredDeviceSettings?.languageCode != null
                ? Value(restoredDeviceSettings!.languageCode)
                : const Value.absent(),
            textScale: restoredDeviceSettings != null
                ? Value(restoredDeviceSettings.textScale)
                : const Value.absent(),
            itemViewMode: restoredDeviceSettings != null
                ? Value(restoredDeviceSettings.itemViewMode)
                : const Value.absent(),
            itemCardSize: restoredDeviceSettings != null
                ? Value(restoredDeviceSettings.itemCardSize)
                : const Value.absent(),
            salePanelSide: restoredDeviceSettings != null
                ? Value(restoredDeviceSettings.salePanelSide)
                : const Value.absent(),
            salePanelWidth: restoredDeviceSettings != null
                ? Value(restoredDeviceSettings.salePanelWidth)
                : const Value.absent(),
          ),
        );
      });

      // Ensure store profile and built-in categories are always present
      await db.ensureInitialized();

      // Replace local photos directory cleanly
      final livePhotosDir = photoStorage.photosDirectory;
      if (await livePhotosDir.exists()) {
        await livePhotosDir.delete(recursive: true);
      }
      await livePhotosDir.create(recursive: true);
      await for (final entity in stagedPhotosDir.list()) {
        if (entity is File) {
          final dest = File(p.join(livePhotosDir.path, p.basename(entity.path)));
          await entity.copy(dest.path);
        }
      }

      return newEpochId;
    } finally {
      if (stagedDb != null) {
        await stagedDb.close();
      }
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    }
  }

  /// Opens a platform-appropriate save dialog (desktop) or saves into the
  /// documents backups folder (mobile) and writes a backup `.zip`.
  Future<String?> pickAndExportBackup({
    required AppDatabase db,
    required PhotoStorageService photoStorage,
  }) async {
    final suggestedName =
        'sari_sari_backup_${AppDateFormat.fileTimestamp(DateTime.now())}.zip';
    File targetFile;

    if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      final location = await getSaveLocation(
        suggestedName: suggestedName,
        acceptedTypeGroups: const [
          XTypeGroup(label: 'Sari-Sari Backup (ZIP)', extensions: ['zip']),
        ],
      );
      if (location == null) return null;
      final outPath = location.path.toLowerCase().endsWith('.zip')
          ? location.path
          : '${location.path}.zip';
      targetFile = File(outPath);
    } else {
      final docsDir = await getApplicationDocumentsDirectory();
      final backupsDir = Directory(p.join(docsDir.path, 'backups'));
      await backupsDir.create(recursive: true);
      targetFile = File(p.join(backupsDir.path, suggestedName));
    }

    await exportBackupToFile(
      db: db,
      photoStorage: photoStorage,
      targetFile: targetFile,
    );
    return targetFile.path;
  }

  /// Lets the user pick a `.zip` backup file to restore.
  Future<File?> pickBackupFileToRestore() async {
    const group = XTypeGroup(
      label: 'Sari-Sari Backup (ZIP)',
      extensions: ['zip'],
    );
    final picked = await openFile(acceptedTypeGroups: const [group]);
    if (picked == null) return null;
    return File(picked.path);
  }
}

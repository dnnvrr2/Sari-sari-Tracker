import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../services/sync_change_recorder.dart';

class SettingsRepository {
  SettingsRepository(this._db) : _recorder = SyncChangeRecorder(_db);

  final AppDatabase _db;
  final SyncChangeRecorder _recorder;

  static const double minTextScale = 0.85;
  static const double maxTextScale = 1.60;
  static const double defaultTextScale = 1.0;
  static const String defaultItemViewMode = 'grid';
  static const String defaultItemCardSize = 'medium';
  static const String defaultSalePanelSide = 'right';
  static const double defaultSalePanelWidth = 360.0;

  Future<DeviceSettingsTableData> getDeviceSettings() {
    return (_db.select(_db.deviceSettingsTable)
          ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
        .getSingle();
  }

  Stream<DeviceSettingsTableData> watchDeviceSettings() {
    return (_db.select(_db.deviceSettingsTable)
          ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
        .watchSingle();
  }

  Future<StoreProfile> getStoreProfile() {
    return (_db.select(_db.storeProfiles)
          ..where((t) => t.id.equals(AppDatabase.defaultStoreProfileId)))
        .getSingle();
  }

  Stream<StoreProfile> watchStoreProfile() {
    return (_db.select(_db.storeProfiles)
          ..where((t) => t.id.equals(AppDatabase.defaultStoreProfileId)))
        .watchSingle();
  }

  /// Updates the store name (synced across family devices).
  Future<void> updateStoreName(String storeName) async {
    final trimmed = storeName.trim();
    await _db.transaction(() async {
      final settings = await getDeviceSettings();
      final current = await getStoreProfile();
      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;

      final payload = <String, Object?>{
        'id': AppDatabase.defaultStoreProfileId,
        'store_name': trimmed,
        'updated_by_device_id': settings.deviceId,
        'updated_at': nowMs,
      };
      final seq = await _recorder.recordLocalMutation(
        settings: settings,
        entityType: 'store_profile',
        entityId: AppDatabase.defaultStoreProfileId,
        baseServerSeq: current.serverSeq,
        payload: payload,
      );

      await (_db.update(_db.storeProfiles)
            ..where((t) => t.id.equals(AppDatabase.defaultStoreProfileId)))
          .write(
        StoreProfilesCompanion(
          storeName: Value(trimmed),
          updatedByDeviceId: Value(settings.deviceId),
          updatedAt: Value(nowMs),
          serverSeq: seq != null ? Value(seq) : const Value.absent(),
        ),
      );
    });
  }

  /// Updates per-device language (`'ceb'` or `'en'`). Never synced.
  Future<void> updateLanguage(String languageCode) async {
    if (languageCode != 'ceb' && languageCode != 'en') {
      throw ArgumentError('Unsupported language: $languageCode');
    }
    await (_db.update(_db.deviceSettingsTable)
          ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
        .write(DeviceSettingsTableCompanion(languageCode: Value(languageCode)));
  }

  /// Updates per-device display options. Never synced.
  Future<void> updateDisplayOptions({
    double? textScale,
    String? itemViewMode,
    String? itemCardSize,
    String? salePanelSide,
    double? salePanelWidth,
  }) async {
    await (_db.update(_db.deviceSettingsTable)
          ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
        .write(
      DeviceSettingsTableCompanion(
        textScale: textScale != null
            ? Value(textScale.clamp(minTextScale, maxTextScale))
            : const Value.absent(),
        itemViewMode: itemViewMode != null
            ? Value(itemViewMode == 'list' ? 'list' : 'grid')
            : const Value.absent(),
        itemCardSize: itemCardSize != null
            ? Value(
                (itemCardSize == 'small' || itemCardSize == 'large')
                    ? itemCardSize
                    : 'medium',
              )
            : const Value.absent(),
        salePanelSide: salePanelSide != null
            ? Value(salePanelSide == 'left' ? 'left' : 'right')
            : const Value.absent(),
        salePanelWidth: salePanelWidth != null
            ? Value(salePanelWidth.clamp(260.0, 640.0))
            : const Value.absent(),
      ),
    );
  }

  Future<void> resetDisplayDefaults() async {
    await updateDisplayOptions(
      textScale: defaultTextScale,
      itemViewMode: defaultItemViewMode,
      itemCardSize: defaultItemCardSize,
      salePanelSide: defaultSalePanelSide,
      salePanelWidth: defaultSalePanelWidth,
    );
  }

  Future<void> updateDeviceName(String deviceName) async {
    final trimmed = deviceName.trim();
    if (trimmed.isEmpty) return;
    await (_db.update(_db.deviceSettingsTable)
          ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
        .write(DeviceSettingsTableCompanion(deviceName: Value(trimmed)));
  }

  Future<void> markBackupCompleted(DateTime when) async {
    await (_db.update(_db.deviceSettingsTable)
          ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
        .write(
      DeviceSettingsTableCompanion(
        lastBackupAt: Value(when.toUtc().millisecondsSinceEpoch),
      ),
    );
  }
}

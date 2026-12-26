import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;

import '../../core/constants/category_icons.dart';
import '../../core/utils/uuid_utils.dart';

part 'app_database.g.dart';

// ---------------------------------------------------------------------------
// Synced Store Tables
// ---------------------------------------------------------------------------

class StoreProfiles extends Table {
  @override
  String get tableName => 'store_profile';

  TextColumn get id => text()();
  TextColumn get storeName => text().withDefault(const Constant(''))();
  TextColumn get updatedByDeviceId => text()();
  IntColumn get updatedAt => integer()();
  IntColumn get serverSeq => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Categories extends Table {
  @override
  String get tableName => 'categories';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get iconKey => text()();
  BoolColumn get isBuiltIn => boolean().withDefault(const Constant(false))();
  TextColumn get builtInKey => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(100))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get deviceId => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get serverSeq => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Items extends Table {
  @override
  String get tableName => 'items';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get categoryId => text().references(Categories, #id)();
  TextColumn get photoPath => text().nullable()();
  TextColumn get photoHash => text().nullable()();
  IntColumn get sellingPriceCentavos => integer()();
  IntColumn get costPriceCentavos => integer().nullable()();
  BoolColumn get hasPackOption =>
      boolean().withDefault(const Constant(false))();
  IntColumn get piecesPerPack => integer().nullable()();
  IntColumn get packSellingPriceCentavos => integer().nullable()();
  IntColumn get packCostPriceCentavos => integer().nullable()();
  IntColumn get lowStockThreshold => integer().withDefault(const Constant(5))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  IntColumn get deletedAt => integer().nullable()();
  IntColumn get restoredAt => integer().nullable()();
  TextColumn get deviceId => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get serverSeq => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Sales extends Table {
  @override
  String get tableName => 'sales';

  TextColumn get id => text()();
  IntColumn get soldAt => integer()();
  IntColumn get totalCentavos => integer()();
  IntColumn get cashReceivedCentavos => integer().nullable()();
  IntColumn get changeCentavos => integer().nullable()();
  BoolColumn get isVoided => boolean().withDefault(const Constant(false))();
  IntColumn get voidedAt => integer().nullable()();
  TextColumn get voidedByDeviceId => text().nullable()();
  TextColumn get deviceId => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get serverSeq => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SaleItems extends Table {
  @override
  String get tableName => 'sale_items';

  TextColumn get id => text()();
  TextColumn get saleId => text().references(Sales, #id)();
  TextColumn get itemId => text().references(Items, #id)();
  TextColumn get itemNameSnapshot => text()();
  TextColumn get categoryIdSnapshot => text()();
  TextColumn get unitType => text()(); // 'piece' or 'pack'
  IntColumn get piecesPerUnit => integer()();
  IntColumn get quantity => integer()();
  IntColumn get unitPriceCentavos => integer()();
  IntColumn get unitCostCentavos => integer().nullable()();
  IntColumn get lineTotalCentavos => integer()();
  IntColumn get lineCostCentavos => integer().nullable()();
  TextColumn get deviceId => text()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class StockMovements extends Table {
  @override
  String get tableName => 'stock_movements';

  TextColumn get id => text()();
  TextColumn get itemId => text().references(Items, #id)();
  TextColumn get movementType =>
      text()(); // 'sale', 'restock', 'void', 'correction'
  IntColumn get deltaPieces => integer()();
  TextColumn get saleId => text().nullable().references(Sales, #id)();
  TextColumn get saleItemId => text().nullable().references(SaleItems, #id)();
  TextColumn get note => text().nullable()();
  TextColumn get deviceId => text()();
  IntColumn get createdAt => integer()();
  IntColumn get serverSeq => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// Local Device & Sync Tables (Not Synced as Store Records)
// ---------------------------------------------------------------------------

class DeviceSettingsTable extends Table {
  @override
  String get tableName => 'device_settings';

  IntColumn get id => integer()();
  TextColumn get deviceId => text()();
  TextColumn get deviceName => text()();
  TextColumn get identityPublicKey => text()();
  TextColumn get identityPrivateKey => text()();
  TextColumn get deviceRole =>
      text().withDefault(const Constant('standalone'))();
  TextColumn get syncEpochId => text()();
  TextColumn get pairedMainDeviceId => text().nullable()();
  TextColumn get pairedMainPublicKey => text().nullable()();
  TextColumn get pairedMainHost => text().nullable()();
  IntColumn get pairedMainPort => integer().nullable()();
  IntColumn get lastSyncedServerSeq =>
      integer().withDefault(const Constant(0))();
  TextColumn get languageCode => text().nullable()();
  RealColumn get textScale => real().withDefault(const Constant(1.0))();
  TextColumn get itemViewMode =>
      text().withDefault(const Constant('grid'))();
  TextColumn get itemCardSize =>
      text().withDefault(const Constant('medium'))();
  TextColumn get salePanelSide =>
      text().withDefault(const Constant('right'))();
  RealColumn get salePanelWidth => real().withDefault(const Constant(360.0))();
  IntColumn get lastBackupAt => integer().nullable()();
  IntColumn get backupReminderDays =>
      integer().withDefault(const Constant(7))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class PairedDevices extends Table {
  @override
  String get tableName => 'paired_devices';

  TextColumn get deviceId => text()();
  TextColumn get deviceName => text()();
  TextColumn get publicKey => text()();
  TextColumn get status =>
      text()(); // 'pending', 'approved', 'removed'
  IntColumn get approvedAt => integer().nullable()();
  IntColumn get lastSeenAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {deviceId};
}

class SyncEvents extends Table {
  @override
  String get tableName => 'sync_events';

  IntColumn get serverSeq => integer().autoIncrement()();
  TextColumn get eventId => text().unique()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get payloadJson => text()();
  TextColumn get originDeviceId => text()();
  IntColumn get createdAt => integer()();
}

class SyncOutbox extends Table {
  @override
  String get tableName => 'sync_outbox';

  TextColumn get mutationId => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  IntColumn get baseServerSeq => integer().withDefault(const Constant(0))();
  TextColumn get payloadJson => text()();
  TextColumn get photoPath => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {mutationId};
}

@DriftDatabase(
  tables: [
    StoreProfiles,
    Categories,
    Items,
    Sales,
    SaleItems,
    StockMovements,
    DeviceSettingsTable,
    PairedDevices,
    SyncEvents,
    SyncOutbox,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  factory AppDatabase.forFile(File file) {
    return AppDatabase(NativeDatabase(file));
  }

  factory AppDatabase.inMemory() {
    return AppDatabase(NativeDatabase.memory());
  }

  static const String defaultDatabaseFileName = 'sari_sari_tracker.sqlite';
  static const String defaultStoreProfileId = 'default';
  static const int singletonSettingsId = 1;

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createIndexes();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _createIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_items_category ON items (category_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_items_deleted ON items (is_deleted)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_items_server_seq ON items (server_seq)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_sales_sold_at ON sales (sold_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_sale_items_sale ON sale_items (sale_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_sale_items_item ON sale_items (item_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_stock_movements_item ON stock_movements (item_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_stock_movements_created ON stock_movements (created_at)',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_stock_movements_sale_item_type '
      'ON stock_movements (sale_item_id, movement_type) '
      'WHERE sale_item_id IS NOT NULL',
    );
  }

  /// Ensures singleton device settings (including Ed25519 identity keypair),
  /// store profile, and the 10 built-in categories exist. Safe to call on
  /// every startup.
  Future<DeviceSettingsTableData> ensureInitialized({
    String? defaultDeviceName,
  }) async {
    final existing = await (select(deviceSettingsTable)
          ..where((t) => t.id.equals(singletonSettingsId)))
        .getSingleOrNull();

    late final DeviceSettingsTableData settings;
    if (existing != null) {
      settings = existing;
    } else {
      final algorithm = Ed25519();
      final keyPair = await algorithm.newKeyPair();
      final publicKey = await keyPair.extractPublicKey();
      final privateKeyBytes = await keyPair.extractPrivateKeyBytes();

      final newDeviceId = UuidUtils.newId();
      final newEpochId = UuidUtils.newId();
      final companion = DeviceSettingsTableCompanion.insert(
        id: const Value(singletonSettingsId),
        deviceId: newDeviceId,
        deviceName: defaultDeviceName ?? _defaultDeviceName(),
        identityPublicKey: base64Encode(publicKey.bytes),
        identityPrivateKey: base64Encode(privateKeyBytes),
        syncEpochId: newEpochId,
      );
      await into(deviceSettingsTable).insert(companion);
      settings = await (select(deviceSettingsTable)
            ..where((t) => t.id.equals(singletonSettingsId)))
          .getSingle();
    }

    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;

    // Seed store profile if absent
    await into(storeProfiles).insert(
      StoreProfilesCompanion.insert(
        id: defaultStoreProfileId,
        storeName: const Value(''),
        updatedByDeviceId: settings.deviceId,
        updatedAt: nowMs,
      ),
      mode: InsertMode.insertOrIgnore,
    );

    // Seed the 10 built-in categories with deterministic UUIDs
    await batch((b) {
      for (final def in CategoryIcons.builtInCategories) {
        b.insert(
          categories,
          CategoriesCompanion.insert(
            id: UuidUtils.builtInCategoryId(def.key),
            name: def.defaultName,
            iconKey: def.iconKey,
            isBuiltIn: const Value(true),
            builtInKey: Value(def.key),
            sortOrder: Value(def.sortOrder),
            deviceId: settings.deviceId,
            createdAt: nowMs,
            updatedAt: nowMs,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });

    return settings;
  }

  /// Creates an atomic, consistent SQLite snapshot at [targetFile] using
  /// `VACUUM INTO`, safe even while the database is open.
  Future<void> exportSnapshotToFile(File targetFile) async {
    if (await targetFile.exists()) {
      await targetFile.delete();
    }
    await targetFile.parent.create(recursive: true);
    final escaped = p.normalize(targetFile.path).replaceAll("'", "''");
    await customStatement("VACUUM INTO '$escaped'");
  }

  static String _defaultDeviceName() {
    if (Platform.isAndroid) return 'Android Phone';
    if (Platform.isIOS) return 'iPhone / iPad';
    if (Platform.isWindows) return 'Windows PC';
    if (Platform.isMacOS) return 'Mac';
    if (Platform.isLinux) return 'Linux PC';
    return 'Store Device';
  }
}

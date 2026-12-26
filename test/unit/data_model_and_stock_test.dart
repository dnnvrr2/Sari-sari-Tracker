import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_sari_tracker/core/constants/category_icons.dart';
import 'package:sari_sari_tracker/core/utils/uuid_utils.dart';
import 'package:sari_sari_tracker/data/db/app_database.dart';
import 'package:sari_sari_tracker/data/models/sale_models.dart';
import 'package:sari_sari_tracker/data/repositories/categories_repository.dart';
import 'package:sari_sari_tracker/data/repositories/items_repository.dart';
import 'package:sari_sari_tracker/data/repositories/sales_repository.dart';
import 'package:sari_sari_tracker/data/repositories/settings_repository.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository settingsRepo;
  late CategoriesRepository categoriesRepo;
  late ItemsRepository itemsRepo;
  late SalesRepository salesRepo;

  setUp(() async {
    db = AppDatabase.inMemory();
    await db.ensureInitialized(defaultDeviceName: 'Test Phone');
    settingsRepo = SettingsRepository(db);
    categoriesRepo = CategoriesRepository(db);
    itemsRepo = ItemsRepository(db);
    salesRepo = SalesRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('seeds 10 built-in categories, device identity keys, and store profile',
      () async {
    final cats = await categoriesRepo.getActiveCategories();
    expect(cats.length, 10);
    expect(cats.every((c) => c.isBuiltIn), isTrue);
    expect(
      cats.map((c) => c.builtInKey).toSet(),
      CategoryIcons.builtInCategories.map((d) => d.key).toSet(),
    );

    final settings = await settingsRepo.getDeviceSettings();
    expect(settings.deviceId, isNotEmpty);
    expect(settings.identityPublicKey, isNotEmpty);
    expect(settings.identityPrivateKey, isNotEmpty);
    expect(settings.syncEpochId, isNotEmpty);
    expect(settings.deviceRole, 'standalone');
    expect(settings.languageCode, isNull);

    final store = await settingsRepo.getStoreProfile();
    expect(store.id, AppDatabase.defaultStoreProfileId);
    expect(store.storeName, '');
  });

  test('supports custom categories with icons while protecting built-ins',
      () async {
    final custom = await categoriesRepo.createCustomCategory(
      name: 'School Supplies',
      iconKey: 'pencil',
    );
    expect(custom.isBuiltIn, isFalse);
    expect(custom.iconKey, 'pencil');

    var cats = await categoriesRepo.getActiveCategories();
    expect(cats.length, 11);

    await categoriesRepo.updateCustomCategory(
      id: custom.id,
      name: 'School & Office',
      iconKey: 'star',
    );
    final updated = await categoriesRepo.getCategoryById(custom.id);
    expect(updated!.name, 'School & Office');
    expect(updated.iconKey, 'star');

    await categoriesRepo.softDeleteCustomCategory(custom.id);
    cats = await categoriesRepo.getActiveCategories();
    expect(cats.length, 10);

    final builtInId = UuidUtils.builtInCategoryId('drinks');
    expect(
      () => categoriesRepo.softDeleteCustomCategory(builtInId),
      throwsStateError,
    );
  });

  test(
      'computes stock from stock_movements for piece/pack sales, idempotent voids, negative stock, and corrections',
      () async {
    final coffeeCatId = UuidUtils.builtInCategoryId('coffee_milk');
    final item = await itemsRepo.createItem(
      name: '3-in-1 Coffee',
      categoryId: coffeeCatId,
      sellingPriceCentavos: 900, // ₱9.00 per piece
      costPriceCentavos: 700, // ₱7.00 per piece
      hasPackOption: true,
      piecesPerPack: 10,
      packSellingPriceCentavos: 8500, // ₱85.00 per pack
      initialStockPieces: 15,
      lowStockThreshold: 5,
    );
    expect(item.stockPieces, 15);
    expect(item.effectivePackCostCentavos, 7000);

    // Sell 1 pack (10 pcs) + 2 pieces = 12 pcs total -> 3 pcs left
    final sale = await salesRepo.recordSale(
      lines: [
        SaleLineInput(
          itemId: item.id,
          unitType: SaleUnitType.pack,
          quantity: 1,
        ),
        SaleLineInput(
          itemId: item.id,
          unitType: SaleUnitType.piece,
          quantity: 2,
        ),
      ],
      cashReceivedCentavos: 11000,
    );
    expect(sale.sale.totalCentavos, 8500 + 1800);
    expect(sale.sale.changeCentavos, 11000 - 10300);
    expect(await itemsRepo.computeStockPieces(item.id), 3);

    // Edit item's piecesPerPack later (10 -> 12) and price (900 -> 1000)
    await itemsRepo.updateItem(
      itemId: item.id,
      name: '3-in-1 Coffee',
      categoryId: coffeeCatId,
      sellingPriceCentavos: 1000,
      costPriceCentavos: 700,
      hasPackOption: true,
      piecesPerPack: 12,
      packSellingPriceCentavos: 10000,
    );

    // Voiding the earlier sale must restore the HISTORICAL 12 pieces (10 + 2), not 14!
    await salesRepo.voidSale(sale.sale.id);
    expect(await itemsRepo.computeStockPieces(item.id), 15);

    // Voiding again must be strictly idempotent (no double-restore)
    await salesRepo.voidSale(sale.sale.id);
    expect(await itemsRepo.computeStockPieces(item.id), 15);

    // Oversell past 0 (sell 18 pcs when only 15 in stock) -> stock becomes -3, sale kept
    await salesRepo.recordSale(
      lines: [
        SaleLineInput(
          itemId: item.id,
          unitType: SaleUnitType.piece,
          quantity: 18,
        ),
      ],
    );
    final negItem = await itemsRepo.getItemWithStock(item.id);
    expect(negItem!.stockPieces, -3);
    expect(negItem.isNegativeStock, isTrue);

    // Owner fixes negative stock with a 'correction' movement to actual count 4
    final fixed = await itemsRepo.correctStock(
      itemId: item.id,
      targetStockPieces: 4,
    );
    expect(fixed, 4);
    final movements = await itemsRepo.getStockMovementsForItem(item.id);
    expect(
      movements.any((m) => m.movementType == 'correction' && m.deltaPieces == 7),
      isTrue,
    );
  });

  test(
      'soft-delete keeps past sales, allows offline sales of deleted item, and only Main Phone can restore',
      () async {
    final snacksId = UuidUtils.builtInCategoryId('snacks');
    final item = await itemsRepo.createItem(
      name: 'Crackers',
      categoryId: snacksId,
      sellingPriceCentavos: 800,
      initialStockPieces: 10,
    );

    final earlierSale = await salesRepo.recordSale(
      lines: [
        SaleLineInput(
          itemId: item.id,
          unitType: SaleUnitType.piece,
          quantity: 2,
        ),
      ],
    );

    await itemsRepo.softDeleteItem(item.id);
    expect(await itemsRepo.getActiveItemsWithStock(), isEmpty);
    expect((await itemsRepo.watchDeletedItemsWithStock().first).length, 1);

    // Past sale remains intact
    final loadedSale = await salesRepo.getSaleWithItems(earlierSale.sale.id);
    expect(loadedSale, isNotNull);
    expect(loadedSale!.items.first.unitPriceCentavos, 800);

    // Offline sale of a deleted item is still saved
    final offlineSale = await salesRepo.recordSale(
      lines: [
        SaleLineInput(
          itemId: item.id,
          unitType: SaleUnitType.piece,
          quantity: 1,
        ),
      ],
    );
    expect(offlineSale.sale.totalCentavos, 800);
    expect(await itemsRepo.computeStockPieces(item.id), 7);

    // Helper device is blocked from restoring deleted items
    await (db.update(db.deviceSettingsTable)
          ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
        .write(const DeviceSettingsTableCompanion(deviceRole: Value('helper')));
    expect(
      () => itemsRepo.restoreDeletedItem(item.id),
      throwsA(isA<MainPhoneOnlyException>()),
    );

    // Main Phone can restore deleted items
    await (db.update(db.deviceSettingsTable)
          ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
        .write(const DeviceSettingsTableCompanion(deviceRole: Value('main')));
    await itemsRepo.restoreDeletedItem(item.id);
    final active = await itemsRepo.getActiveItemsWithStock();
    expect(active.length, 1);
    expect(active.first.item.restoredAt, isNotNull);
  });

  test('sync recorder logs store changes on main/helper but keeps display/language local',
      () async {
    // Switch to helper role and verify outbox behavior
    await (db.update(db.deviceSettingsTable)
          ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
        .write(const DeviceSettingsTableCompanion(deviceRole: Value('helper')));

    // Per-device settings must NOT enqueue to sync_outbox
    await settingsRepo.updateLanguage('ceb');
    await settingsRepo.updateDisplayOptions(
      textScale: 1.4,
      itemViewMode: 'list',
      itemCardSize: 'large',
      salePanelSide: 'left',
      salePanelWidth: 420,
    );
    expect(await db.select(db.syncOutbox).get(), isEmpty);

    // Synced store name MUST enqueue to sync_outbox
    await settingsRepo.updateStoreName('Tindahan ni Ate Nena');
    final outbox = await db.select(db.syncOutbox).get();
    expect(outbox.length, 1);
    expect(outbox.first.entityType, 'store_profile');
  });
}

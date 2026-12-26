import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sari_sari_tracker/core/utils/uuid_utils.dart';
import 'package:sari_sari_tracker/data/db/app_database.dart';
import 'package:sari_sari_tracker/data/models/sale_models.dart';
import 'package:sari_sari_tracker/data/repositories/categories_repository.dart';
import 'package:sari_sari_tracker/data/repositories/items_repository.dart';
import 'package:sari_sari_tracker/data/repositories/sales_repository.dart';
import 'package:sari_sari_tracker/data/repositories/settings_repository.dart';

void main() {
  test('items, custom categories, stock movements, sales, and settings survive restart',
      () async {
    final tempDir = await Directory.systemTemp.createTemp('sari_sari_restart_');
    final dbFile = File(p.join(tempDir.path, 'store.sqlite'));

    try {
      // Session 1: initialize and write data
      final db1 = AppDatabase.forFile(dbFile);
      final initialSettings =
          await db1.ensureInitialized(defaultDeviceName: 'Main Android');
      final settingsRepo1 = SettingsRepository(db1);
      final categoriesRepo1 = CategoriesRepository(db1);
      final itemsRepo1 = ItemsRepository(db1);
      final salesRepo1 = SalesRepository(db1);

      await settingsRepo1.updateLanguage('ceb');
      await settingsRepo1.updateStoreName('Tindahan ni Nanay');
      await settingsRepo1.updateDisplayOptions(
        textScale: 1.35,
        itemViewMode: 'list',
        itemCardSize: 'large',
        salePanelSide: 'left',
        salePanelWidth: 400,
      );

      final customCat = await categoriesRepo1.createCustomCategory(
        name: 'Frozen',
        iconKey: 'ice_cream',
      );
      final item = await itemsRepo1.createItem(
        name: 'Ice Candy',
        categoryId: customCat.id,
        sellingPriceCentavos: 500,
        costPriceCentavos: 300,
        initialStockPieces: 20,
      );
      final sale = await salesRepo1.recordSale(
        lines: [
          SaleLineInput(
            itemId: item.id,
            unitType: SaleUnitType.piece,
            quantity: 3,
          ),
        ],
        cashReceivedCentavos: 2000,
      );
      await db1.close();

      // Session 2: reopen brand-new AppDatabase on the same file
      final db2 = AppDatabase.forFile(dbFile);
      await db2.ensureInitialized();
      final settingsRepo2 = SettingsRepository(db2);
      final categoriesRepo2 = CategoriesRepository(db2);
      final itemsRepo2 = ItemsRepository(db2);
      final salesRepo2 = SalesRepository(db2);

      final persistedSettings = await settingsRepo2.getDeviceSettings();
      expect(persistedSettings.deviceId, initialSettings.deviceId);
      expect(
        persistedSettings.identityPublicKey,
        initialSettings.identityPublicKey,
      );
      expect(persistedSettings.languageCode, 'ceb');
      expect(persistedSettings.textScale, closeTo(1.35, 0.001));
      expect(persistedSettings.itemViewMode, 'list');
      expect(persistedSettings.itemCardSize, 'large');
      expect(persistedSettings.salePanelSide, 'left');
      expect(persistedSettings.salePanelWidth, closeTo(400.0, 0.1));

      final persistedStore = await settingsRepo2.getStoreProfile();
      expect(persistedStore.storeName, 'Tindahan ni Nanay');

      final persistedCats = await categoriesRepo2.getActiveCategories();
      expect(persistedCats.length, 11);
      expect(persistedCats.any((c) => c.id == customCat.id), isTrue);

      final persistedItem = await itemsRepo2.getItemWithStock(item.id);
      expect(persistedItem, isNotNull);
      expect(persistedItem!.stockPieces, 17);

      final persistedSale = await salesRepo2.getSaleWithItems(sale.sale.id);
      expect(persistedSale, isNotNull);
      expect(persistedSale!.sale.totalCentavos, 1500);
      expect(persistedSale.sale.changeCentavos, 500);
      expect(
        UuidUtils.builtInCategoryId('drinks'),
        isNotEmpty,
      );

      await db2.close();
    } finally {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    }
  });
}

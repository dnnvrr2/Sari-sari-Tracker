import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_sari_tracker/app.dart';
import 'package:sari_sari_tracker/core/utils/uuid_utils.dart';
import 'package:sari_sari_tracker/data/db/app_database.dart';
import 'package:sari_sari_tracker/data/models/sale_models.dart';
import 'package:sari_sari_tracker/data/repositories/items_repository.dart';
import 'package:sari_sari_tracker/data/repositories/sales_repository.dart';
import 'package:sari_sari_tracker/data/repositories/settings_repository.dart';
import 'package:sari_sari_tracker/data/services/photo_storage_service.dart';
import 'package:sari_sari_tracker/state/app_providers.dart';

void main() {
  late Directory tempDir;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('sari_sari_items_widget_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<AppDatabase> createDb(
    WidgetTester tester, {
    String languageCode = 'en',
    double textScale = 1.0,
    String viewMode = 'grid',
  }) async {
    return (await tester.runAsync(() async {
      final db = AppDatabase.inMemory();
      await db.ensureInitialized();
      final settingsRepo = SettingsRepository(db);
      await settingsRepo.updateLanguage(languageCode);
      await settingsRepo.updateDisplayOptions(
        textScale: textScale,
        itemViewMode: viewMode,
      );
      return db;
    }))!;
  }

  /// Advances enough frames for Drift streams and Material route/dialog
  /// transitions (~350ms) to finish cleanly without hitting infinite spinners.
  Future<void> pumpFrames(WidgetTester tester, [int steps = 4]) async {
    for (var i = 0; i < steps; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> disposeTreeAndCloseDb(
    WidgetTester tester,
    AppDatabase db,
  ) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 60));
    await tester.runAsync(db.close);
    await tester.pump(const Duration(milliseconds: 60));
  }

  Widget buildApp(AppDatabase db) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        photoStorageProvider.overrideWithValue(
          PhotoStorageService(baseDirectory: tempDir),
        ),
        selectedNavIndexProvider.overrideWith((ref) => 1), // Items tab
      ],
      child: const SariSariApp(),
    );
  }

  testWidgets(
      'adds a tingi item, restocks by packs, deletes with confirmation, and restores on Main Phone',
      (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1024, 900);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = await createDb(tester, languageCode: 'en');
    try {
      await tester.pumpWidget(buildApp(db));
      await pumpFrames(tester);

      // Empty state shown initially
      expect(find.text('No items yet'), findsOneWidget);

      // Tap Add Item
      await tester.tap(find.byKey(const ValueKey('items_add_btn')));
      await pumpFrames(tester);

      // Fill out tingi item form
      await tester.enterText(
        find.byKey(const ValueKey('item_name_field')),
        '3-in-1 Coffee',
      );
      await tester.enterText(
        find.byKey(const ValueKey('item_price_field')),
        '9',
      );
      await tester.enterText(
        find.byKey(const ValueKey('item_cost_field')),
        '7',
      );

      // Enable tingi pack switch
      await tester.ensureVisible(
        find.byKey(const ValueKey('item_tingi_switch')),
      );
      await tester.tap(find.byKey(const ValueKey('item_tingi_switch')));
      await pumpFrames(tester);

      await tester.enterText(
        find.byKey(const ValueKey('item_pack_size_field')),
        '12',
      );
      await tester.enterText(
        find.byKey(const ValueKey('item_pack_price_field')),
        '100',
      );
      await tester.enterText(
        find.byKey(const ValueKey('item_stock_field')),
        '24',
      );

      await tester.ensureVisible(find.byKey(const ValueKey('item_save_btn')));
      await tester.tap(find.byKey(const ValueKey('item_save_btn')));
      await tester.pumpAndSettle();

      // Item now appears in Items screen
      expect(find.text('3-in-1 Coffee'), findsOneWidget);
      expect(find.text('₱9.00'), findsOneWidget);
      expect(find.textContaining('₱100.00'), findsOneWidget);
      expect(find.text('24 pcs left'), findsOneWidget);

      // Fetch created item ID
      final items = await tester.runAsync(
        () => ItemsRepository(db).getActiveItemsWithStock(),
      );
      final itemId = items!.first.id;

      // Quick Add Stock by packs (+2 packs x 12 = +24 -> 48 pcs)
      await tester.tap(find.byKey(ValueKey('add_stock_btn_$itemId')));
      await pumpFrames(tester);
      await tester.tap(find.byKey(const ValueKey('restock_unit_pack')));
      await pumpFrames(tester);
      await tester.enterText(
        find.byKey(const ValueKey('restock_qty_field')),
        '2',
      );
      await pumpFrames(tester);
      expect(find.text('Adding 24 pcs -> New stock: 48 pcs'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('restock_save_btn')));
      await pumpFrames(tester);
      expect(find.text('48 pcs left'), findsOneWidget);

      // Delete item with confirmation dialog
      await tester.tap(find.byKey(ValueKey('delete_item_btn_$itemId')));
      await pumpFrames(tester);
      expect(find.text('Delete this item?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await pumpFrames(tester);

      expect(find.text('No items yet'), findsOneWidget);
      expect(find.byKey(const ValueKey('items_deleted_btn')), findsOneWidget);

      // Restore deleted item on Main Phone / standalone
      await tester.tap(find.byKey(const ValueKey('items_deleted_btn')));
      await pumpFrames(tester);
      await tester.tap(find.byKey(ValueKey('restore_item_$itemId')));
      await pumpFrames(tester);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Close'));
      await pumpFrames(tester);

      expect(find.text('3-in-1 Coffee'), findsOneWidget);
      expect(find.text('48 pcs left'), findsOneWidget);
    } finally {
      await disposeTreeAndCloseDb(tester, db);
    }
  });

  testWidgets(
      'shows localized negative stock warning in Bisaya and fixes stock with correction movement',
      (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(900, 900);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = await createDb(tester, languageCode: 'ceb');
    try {
      late String itemId;
      await tester.runAsync(() async {
        final itemsRepo = ItemsRepository(db);
        final salesRepo = SalesRepository(db);
        final item = await itemsRepo.createItem(
          name: 'Sardinas',
          categoryId: UuidUtils.builtInCategoryId('canned_goods'),
          sellingPriceCentavos: 2600,
          initialStockPieces: 2,
        );
        itemId = item.id;
        await salesRepo.recordSale(
          lines: [
            SaleLineInput(
              itemId: itemId,
              unitType: SaleUnitType.piece,
              quantity: 5,
            ),
          ],
        );
      });

      await tester.pumpWidget(buildApp(db));
      await pumpFrames(tester);

      // Negative stock warning in Bisaya
      expect(
        find.text(
          'Sobra ang nabaligya (-3 buok). Palihug i-check ug tarunga ang stock.',
        ),
        findsOneWidget,
      );

      // Tap Fix Stock -> enter 8 -> Save
      await tester.tap(find.byKey(ValueKey('fix_stock_btn_$itemId')));
      await pumpFrames(tester);
      await tester.enterText(
        find.byKey(const ValueKey('fix_stock_field')),
        '8',
      );
      await tester.tap(find.byKey(const ValueKey('fix_stock_save_btn')));
      await pumpFrames(tester);

      expect(find.text('8 buok nahibilin'), findsOneWidget);
      expect(find.byKey(ValueKey('fix_stock_btn_$itemId')), findsNothing);

      final movements = await tester.runAsync(
        () => ItemsRepository(db).getStockMovementsForItem(itemId),
      );
      expect(
        movements!
            .any((m) => m.movementType == 'correction' && m.deltaPieces == 11),
        isTrue,
      );
    } finally {
      await disposeTreeAndCloseDb(tester, db);
    }
  });

  testWidgets('creates a custom category with chosen icon and filters items',
      (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1024, 900);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = await createDb(tester, languageCode: 'en');
    try {
      await tester.pumpWidget(buildApp(db));
      await pumpFrames(tester);

      // Open Categories manager -> Add Category
      await tester.tap(find.byKey(const ValueKey('items_categories_btn')));
      await pumpFrames(tester);
      await tester.tap(find.byKey(const ValueKey('add_category_btn')));
      await pumpFrames(tester);

      await tester.enterText(
        find.byKey(const ValueKey('category_name_field')),
        'Frozen Goods',
      );
      await tester.tap(find.byKey(const ValueKey('cat_icon_ice_cream')));
      await pumpFrames(tester);
      await tester.tap(find.byKey(const ValueKey('category_save_btn')));
      await pumpFrames(tester);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Close'));
      await pumpFrames(tester);

      // Custom category chip appears in filter bar
      expect(find.text('Frozen Goods'), findsOneWidget);
    } finally {
      await disposeTreeAndCloseDb(tester, db);
    }
  });

  testWidgets(
      'Items screen renders cleanly with zero overflow across en/ceb, 85%/160% text scales, grid/list, and phone/tablet/desktop widths',
      (tester) async {
    final viewports = <String, Size>{
      'phone': const Size(360, 640),
      'tablet': const Size(800, 1024),
      'desktop': const Size(1280, 800),
    };
    const languages = ['en', 'ceb'];
    const scales = [0.85, 1.60];
    const viewModes = ['grid', 'list'];

    final errors = <FlutterErrorDetails>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      errors.add(details);
    };
    addTearDown(() {
      FlutterError.onError = previousOnError;
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    try {
      for (final viewport in viewports.entries) {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = viewport.value;

        for (final lang in languages) {
          for (final scale in scales) {
            for (final viewMode in viewModes) {
              final db = await createDb(
                tester,
                languageCode: lang,
                textScale: scale,
                viewMode: viewMode,
              );
              try {
                await tester.runAsync(() async {
                  final itemsRepo = ItemsRepository(db);
                  final salesRepo = SalesRepository(db);
                  await itemsRepo.createItem(
                    name: 'Lucky Me Pancit Canton Calamansi Family Pack',
                    categoryId: UuidUtils.builtInCategoryId('noodles'),
                    sellingPriceCentavos: 1850,
                    hasPackOption: true,
                    piecesPerPack: 6,
                    packSellingPriceCentavos: 10500,
                    initialStockPieces: 18,
                  );
                  final neg = await itemsRepo.createItem(
                    name: 'Coke Mismo 295ml',
                    categoryId: UuidUtils.builtInCategoryId('drinks'),
                    sellingPriceCentavos: 2000,
                    initialStockPieces: 1,
                  );
                  await salesRepo.recordSale(
                    lines: [
                      SaleLineInput(
                        itemId: neg.id,
                        unitType: SaleUnitType.piece,
                        quantity: 3,
                      ),
                    ],
                  );
                });

                await tester.pumpWidget(buildApp(db));
                await pumpFrames(tester, 3);

                // First item alphabetically is visible immediately; scroll to verify second too
                expect(find.text('Coke Mismo 295ml'), findsOneWidget);
                final listFinder = find.byType(Scrollable).last;
                await tester.scrollUntilVisible(
                  find.text('Lucky Me Pancit Canton Calamansi Family Pack'),
                  200,
                  scrollable: listFinder,
                );
                expect(
                  find.text('Lucky Me Pancit Canton Calamansi Family Pack'),
                  findsOneWidget,
                );
              } finally {
                await disposeTreeAndCloseDb(tester, db);
              }
            }
          }
        }
      }
    } finally {
      FlutterError.onError = previousOnError;
    }

    expect(
      errors,
      isEmpty,
      reason: errors.map((e) => e.exceptionAsString()).join('\n'),
    );
  });
}

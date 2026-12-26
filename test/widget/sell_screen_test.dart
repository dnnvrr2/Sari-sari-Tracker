import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_sari_tracker/app.dart';
import 'package:sari_sari_tracker/core/utils/uuid_utils.dart';
import 'package:sari_sari_tracker/data/db/app_database.dart';
import 'package:sari_sari_tracker/data/repositories/items_repository.dart';
import 'package:sari_sari_tracker/data/repositories/settings_repository.dart';
import 'package:sari_sari_tracker/data/services/photo_storage_service.dart';
import 'package:sari_sari_tracker/state/app_providers.dart';

void main() {
  late Directory tempDir;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('sari_sari_sell_widget_');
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

  Future<void> pumpFrames(WidgetTester tester, [int steps = 4]) async {
    for (var i = 0; i < steps; i++) {
      await tester.pump(const Duration(milliseconds: 100));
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
        selectedNavIndexProvider.overrideWith((ref) => 0), // Sell tab
      ],
      child: const SariSariApp(),
    );
  }

  testWidgets(
      'records piece and pack sale with change, decreases stock, and Undo restores stock',
      (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1280, 800);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = await createDb(tester, languageCode: 'en');
    try {
      late String coffeeId;
      await tester.runAsync(() async {
        final item = await ItemsRepository(db).createItem(
          name: '3-in-1 Coffee',
          categoryId: UuidUtils.builtInCategoryId('coffee_milk'),
          sellingPriceCentavos: 900, // ₱9.00
          hasPackOption: true,
          piecesPerPack: 10,
          packSellingPriceCentavos: 8500, // ₱85.00
          initialStockPieces: 20,
        );
        coffeeId = item.id;
      });

      await tester.pumpWidget(buildApp(db));
      await pumpFrames(tester);

      // Add 1 pack (10 pcs, ₱85.00) and 2 pieces (2 pcs, ₱18.00) -> Total ₱103.00
      await tester.tap(find.byKey(ValueKey('sell_add_pack_$coffeeId')));
      await pumpFrames(tester, 2);
      await tester.tap(find.byKey(ValueKey('sell_add_piece_$coffeeId')));
      await pumpFrames(tester, 2);
      await tester.tap(find.byKey(ValueKey('cart_inc_${coffeeId}_piece')));
      await pumpFrames(tester, 2);

      expect(find.byKey(const ValueKey('sell_total_text')), findsOneWidget);
      expect(find.text('₱103.00'), findsOneWidget);

      // Enter cash received: ₱150 -> Change: ₱47.00
      await tester.enterText(
        find.byKey(const ValueKey('sell_cash_field')),
        '150',
      );
      await pumpFrames(tester, 2);
      expect(find.text('₱47.00'), findsOneWidget);

      // Save Sale -> stock drops from 20 to 8
      await tester.tap(find.byKey(const ValueKey('sell_save_btn')));
      await pumpFrames(tester);

      final stockAfterSale = await tester.runAsync(
        () => ItemsRepository(db).computeStockPieces(coffeeId),
      );
      expect(stockAfterSale, 8);
      expect(find.byKey(const ValueKey('last_sale_undo_banner')), findsOneWidget);

      // Tap Undo -> stock restored back to 20
      await tester.tap(find.byKey(const ValueKey('undo_last_sale_btn')));
      await pumpFrames(tester);

      final stockAfterUndo = await tester.runAsync(
        () => ItemsRepository(db).computeStockPieces(coffeeId),
      );
      expect(stockAfterUndo, 20);
    } finally {
      await disposeTreeAndCloseDb(tester, db);
    }
  });

  testWidgets('desktop sale panel can move left/right and resize by dragging',
      (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1280, 800);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = await createDb(tester, languageCode: 'en');
    try {
      await tester.pumpWidget(buildApp(db));
      await pumpFrames(tester);

      // Starts on right edge with width ~360
      final initialBox =
          tester.getRect(find.byKey(const ValueKey('sale_side_panel_box')));
      expect(initialBox.width, closeTo(360.0, 2.0));
      expect(initialBox.left, greaterThan(600));

      // Drag handle left by 80px -> panel on right grows wider (~440px)
      await tester.drag(
        find.byKey(const ValueKey('sale_panel_drag_handle')),
        const Offset(-80, 0),
      );
      await pumpFrames(tester);

      final resizedBox =
          tester.getRect(find.byKey(const ValueKey('sale_side_panel_box')));
      expect(resizedBox.width, closeTo(440.0, 10.0));

      // Persisted in device_settings
      final settingsAfterDrag = await tester.runAsync(
        () => SettingsRepository(db).getDeviceSettings(),
      );
      expect(settingsAfterDrag!.salePanelWidth, closeTo(440.0, 10.0));

      // Move panel to Left
      await tester.tap(find.byKey(const ValueKey('toggle_panel_side_btn')));
      await pumpFrames(tester);

      final leftBox =
          tester.getRect(find.byKey(const ValueKey('sale_side_panel_box')));
      expect(leftBox.left, lessThan(300));

      final settingsAfterFlip = await tester.runAsync(
        () => SettingsRepository(db).getDeviceSettings(),
      );
      expect(settingsAfterFlip!.salePanelSide, 'left');
    } finally {
      await disposeTreeAndCloseDb(tester, db);
    }
  });

  testWidgets('phone sticky sale bar opens sheet, saves sale, and Undo banner restores stock',
      (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = await createDb(tester, languageCode: 'ceb');
    try {
      late String itemId;
      await tester.runAsync(() async {
        final item = await ItemsRepository(db).createItem(
          name: 'Coke Mismo',
          categoryId: UuidUtils.builtInCategoryId('drinks'),
          sellingPriceCentavos: 2000,
          initialStockPieces: 10,
        );
        itemId = item.id;
      });

      await tester.pumpWidget(buildApp(db));
      await pumpFrames(tester);

      // Tap item twice -> sticky bottom bar shows ₱40.00
      await tester.tap(find.byKey(ValueKey('sell_item_$itemId')));
      await pumpFrames(tester, 2);
      await tester.ensureVisible(find.byKey(ValueKey('card_inc_$itemId')));
      await pumpFrames(tester, 2);
      await tester.tap(find.byKey(ValueKey('card_inc_$itemId')));
      await pumpFrames(tester, 2);

      expect(find.byKey(const ValueKey('phone_sale_bar')), findsOneWidget);
      expect(find.text('₱40.00'), findsOneWidget);

      // Open Sale Sheet and save sale
      await tester.tap(find.byKey(const ValueKey('phone_open_sale_sheet_btn')));
      await pumpFrames(tester);

      await tester.tap(find.byKey(const ValueKey('sell_save_btn')));
      await pumpFrames(tester);

      final stockAfterSale = await tester.runAsync(
        () => ItemsRepository(db).computeStockPieces(itemId),
      );
      expect(stockAfterSale, 8);

      // Phone Undo banner appears directly on Sell screen
      expect(find.byKey(const ValueKey('phone_undo_banner')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('phone_undo_sale_btn')));
      await pumpFrames(tester);

      final stockAfterUndo = await tester.runAsync(
        () => ItemsRepository(db).computeStockPieces(itemId),
      );
      expect(stockAfterUndo, 10);
    } finally {
      await disposeTreeAndCloseDb(tester, db);
    }
  });

  testWidgets(
      'Sell screen renders cleanly with zero overflow across en/ceb, 85%/160% text scales, grid/list, and phone/tablet/desktop widths',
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
                late String coffeeId;
                await tester.runAsync(() async {
                  final item = await ItemsRepository(db).createItem(
                    name: '3-in-1 Coffee Twin Pack Original',
                    categoryId: UuidUtils.builtInCategoryId('coffee_milk'),
                    sellingPriceCentavos: 1250,
                    hasPackOption: true,
                    piecesPerPack: 10,
                    packSellingPriceCentavos: 12000,
                    initialStockPieces: 15,
                  );
                  coffeeId = item.id;
                });

                await tester.pumpWidget(buildApp(db));
                await pumpFrames(tester, 3);

                // Tap to put an item in the cart so both catalog AND active sale panel/bar are tested
                final addPieceFinder =
                    find.byKey(ValueKey('sell_add_piece_$coffeeId'));
                await tester.ensureVisible(addPieceFinder);
                await pumpFrames(tester, 2);
                await tester.tap(addPieceFinder);
                await pumpFrames(tester, 2);

                if (viewport.key == 'phone') {
                  expect(
                    find.byKey(const ValueKey('phone_sale_bar')),
                    findsOneWidget,
                  );
                } else {
                  expect(
                    find.byKey(const ValueKey('sale_side_panel_box')),
                    findsOneWidget,
                  );
                }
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

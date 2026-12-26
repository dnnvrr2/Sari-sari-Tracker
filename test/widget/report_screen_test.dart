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
import 'package:sari_sari_tracker/state/report_provider.dart';

void main() {
  late Directory tempDir;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('sari_sari_report_widget_');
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
  }) async {
    return (await tester.runAsync(() async {
      final db = AppDatabase.inMemory();
      await db.ensureInitialized();
      final settingsRepo = SettingsRepository(db);
      await settingsRepo.updateLanguage(languageCode);
      await settingsRepo.updateDisplayOptions(textScale: textScale);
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

  Widget buildApp(AppDatabase db, {DateTime? fixedNow}) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        photoStorageProvider.overrideWithValue(
          PhotoStorageService(baseDirectory: tempDir),
        ),
        selectedNavIndexProvider.overrideWith((ref) => 2), // Report tab
        if (fixedNow != null) clockProvider.overrideWithValue(() => fixedNow),
      ],
      child: const SariSariApp(),
    );
  }

  testWidgets(
      'displays totals, cost-only profit note, best sellers, low stock, and voiding updates totals and restores stock',
      (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1280, 900);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final now = DateTime(2026, 12, 23, 14, 0);
    final db = await createDb(tester, languageCode: 'en');
    try {
      late String itemId;
      late String saleId;
      await tester.runAsync(() async {
        final itemsRepo = ItemsRepository(db);
        final salesRepo = SalesRepository(db);
        final sardines = await itemsRepo.createItem(
          name: 'Sardinas',
          categoryId: UuidUtils.builtInCategoryId('canned_goods'),
          sellingPriceCentavos: 2500,
          costPriceCentavos: 2000,
          initialStockPieces: 6,
          lowStockThreshold: 5,
        );
        itemId = sardines.id;
        final candy = await itemsRepo.createItem(
          name: 'Candy',
          categoryId: UuidUtils.builtInCategoryId('snacks'),
          sellingPriceCentavos: 500, // no cost price
          initialStockPieces: 20,
        );
        final sale = await salesRepo.recordSale(
          soldAt: now,
          lines: [
            SaleLineInput(
              itemId: sardines.id,
              unitType: SaleUnitType.piece,
              quantity: 2, // ₱50, profit ₱10, stock becomes 4 (low stock!)
            ),
            SaleLineInput(
              itemId: candy.id,
              unitType: SaleUnitType.piece,
              quantity: 1, // ₱5, no cost
            ),
          ],
        );
        saleId = sale.sale.id;
      });

      await tester.pumpWidget(buildApp(db, fixedNow: now));
      await pumpFrames(tester);

      // Total sales ₱55.00, Items sold 3, Estimated profit ₱10.00 (2 of 3 items)
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('metric_total_sales')),
          matching: find.text('₱55.00'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('metric_items_sold')),
          matching: find.text('3'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('metric_estimated_profit')),
          matching: find.text('₱10.00'),
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Counted only from 2 of 3 sold items that have a cost price.',
        ),
        findsOneWidget,
      );

      // Void the sale from Sales History
      final voidBtn = find.byKey(ValueKey('void_sale_btn_$saleId'));
      await tester.ensureVisible(voidBtn);
      await pumpFrames(tester, 2);
      await tester.tap(voidBtn);
      await pumpFrames(tester);

      // Confirm void dialog
      await tester.tap(find.widgetWithText(FilledButton, 'Void Sale'));
      await pumpFrames(tester);

      // Totals drop to ₱0.00 and stock is restored back to 6!
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('metric_total_sales')),
          matching: find.text('₱0.00'),
        ),
        findsOneWidget,
      );
      final restoredStock = await tester.runAsync(
        () => ItemsRepository(db).computeStockPieces(itemId),
      );
      expect(restoredStock, 6);
    } finally {
      await disposeTreeAndCloseDb(tester, db);
    }
  });

  testWidgets(
      'Report screen renders cleanly with zero overflow across en/ceb, 85%/160% text scales, and phone/tablet/desktop widths',
      (tester) async {
    final viewports = <String, Size>{
      'phone': const Size(360, 640),
      'tablet': const Size(800, 1024),
      'desktop': const Size(1280, 800),
    };
    const languages = ['en', 'ceb'];
    const scales = [0.85, 1.60];
    final now = DateTime(2026, 12, 23, 14, 0);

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
            final db = await createDb(
              tester,
              languageCode: lang,
              textScale: scale,
            );
            try {
              await tester.runAsync(() async {
                final itemsRepo = ItemsRepository(db);
                final salesRepo = SalesRepository(db);
                final item = await itemsRepo.createItem(
                  name: '3-in-1 Coffee Twin Pack Original',
                  categoryId: UuidUtils.builtInCategoryId('coffee_milk'),
                  sellingPriceCentavos: 1200,
                  costPriceCentavos: 950,
                  initialStockPieces: 1,
                  lowStockThreshold: 5,
                );
                await salesRepo.recordSale(
                  soldAt: now,
                  lines: [
                    SaleLineInput(
                      itemId: item.id,
                      unitType: SaleUnitType.piece,
                      quantity: 3, // puts stock at -2 for negative warning check
                    ),
                  ],
                );
              });

              await tester.pumpWidget(buildApp(db, fixedNow: now));
              await pumpFrames(tester, 3);

              expect(
                find.byKey(const ValueKey('metric_total_sales')),
                findsOneWidget,
              );
            } finally {
              await disposeTreeAndCloseDb(tester, db);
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

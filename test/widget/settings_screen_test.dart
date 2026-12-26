import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_sari_tracker/app.dart';
import 'package:sari_sari_tracker/data/db/app_database.dart';
import 'package:sari_sari_tracker/data/repositories/settings_repository.dart';
import 'package:sari_sari_tracker/data/services/photo_storage_service.dart';
import 'package:sari_sari_tracker/state/app_providers.dart';

void main() {
  late Directory tempDir;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('sari_sari_settings_');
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
    String deviceRole = 'standalone',
  }) async {
    return (await tester.runAsync(() async {
      final db = AppDatabase.inMemory();
      await db.ensureInitialized();
      final settingsRepo = SettingsRepository(db);
      await settingsRepo.updateLanguage(languageCode);
      await settingsRepo.updateDisplayOptions(textScale: textScale);
      if (deviceRole != 'standalone') {
        await (db.update(db.deviceSettingsTable)
              ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
            .write(DeviceSettingsTableCompanion(deviceRole: Value(deviceRole)));
      }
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
        selectedNavIndexProvider.overrideWith((ref) => 3), // Settings tab
      ],
      child: const SariSariApp(),
    );
  }

  testWidgets(
      'updates store name, switches language live, updates display options with live preview, and resets to default',
      (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1024, 1200);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = await createDb(tester, languageCode: 'en');
    try {
      await tester.pumpWidget(buildApp(db));
      await pumpFrames(tester);

      // Update store name
      await tester.enterText(
        find.byKey(const ValueKey('settings_store_name_field')),
        'Ate Nena Store',
      );
      await tester.tap(find.byKey(const ValueKey('settings_save_store_btn')));
      await pumpFrames(tester);

      final store = await tester.runAsync(
        () => SettingsRepository(db).getStoreProfile(),
      );
      expect(store!.storeName, 'Ate Nena Store');

      // Switch language to Bisaya live
      await tester.tap(find.byKey(const ValueKey('settings_lang_ceb')));
      await pumpFrames(tester);
      expect(find.text('Hitsura sa Screen'), findsOneWidget);

      // Adjust display options: Extra Large text, List view, Left sale panel
      await tester.ensureVisible(find.byKey(const ValueKey('text_preset_xl')));
      await tester.tap(find.byKey(const ValueKey('text_preset_xl')));
      await pumpFrames(tester);
      expect(find.text('150%'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('settings_view_list')),
      );
      await tester.tap(find.byKey(const ValueKey('settings_view_list')));
      await pumpFrames(tester);

      await tester.ensureVisible(
        find.byKey(const ValueKey('settings_panel_left')),
      );
      await tester.tap(find.byKey(const ValueKey('settings_panel_left')));
      await pumpFrames(tester);

      expect(find.byKey(const ValueKey('settings_live_preview')), findsOneWidget);

      var saved = await tester.runAsync(
        () => SettingsRepository(db).getDeviceSettings(),
      );
      expect(saved!.textScale, closeTo(1.50, 0.01));
      expect(saved.itemViewMode, 'list');
      expect(saved.salePanelSide, 'left');

      // Reset to default
      await tester.ensureVisible(
        find.byKey(const ValueKey('settings_reset_display_btn')),
      );
      await tester.tap(
        find.byKey(const ValueKey('settings_reset_display_btn')),
      );
      await pumpFrames(tester);

      saved = await tester.runAsync(
        () => SettingsRepository(db).getDeviceSettings(),
      );
      expect(saved!.textScale, closeTo(1.0, 0.01));
      expect(saved.itemViewMode, 'grid');
      expect(saved.itemCardSize, 'medium');
      expect(saved.salePanelSide, 'right');
    } finally {
      await disposeTreeAndCloseDb(tester, db);
    }
  });

  testWidgets('disables Restore button and displays explanation on Helper devices',
      (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(900, 1200);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = await createDb(
      tester,
      languageCode: 'en',
      deviceRole: 'helper',
    );
    try {
      await tester.pumpWidget(buildApp(db));
      await pumpFrames(tester);

      final listScrollable = find
          .descendant(
            of: find.byKey(const ValueKey('settings_list_view')),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('settings_restore_helper_notice')),
        300,
        scrollable: listScrollable,
      );
      expect(
        find.byKey(const ValueKey('settings_restore_helper_notice')),
        findsOneWidget,
      );
      final restoreBtn = tester.widget<OutlinedButton>(
        find.byKey(const ValueKey('settings_restore_btn')),
      );
      expect(restoreBtn.onPressed, isNull);
    } finally {
      await disposeTreeAndCloseDb(tester, db);
    }
  });

  testWidgets(
      'Settings screen renders cleanly with zero overflow across en/ceb, 85%/160% text scales, and phone/tablet/desktop widths',
      (tester) async {
    final viewports = <String, Size>{
      'phone': const Size(360, 640),
      'tablet': const Size(800, 1024),
      'desktop': const Size(1280, 800),
    };
    const languages = ['en', 'ceb'];
    const scales = [0.85, 1.60];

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
              await tester.pumpWidget(buildApp(db));
              await pumpFrames(tester, 3);
              expect(
                find.byKey(const ValueKey('settings_store_name_field')),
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

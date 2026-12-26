import 'dart:io';

import 'package:drift/drift.dart';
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
    tempDir = await Directory.systemTemp.createTemp('sari_sari_widget_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<AppDatabase> createDb(
    WidgetTester tester, {
    String? languageCode,
    double textScale = 1.0,
  }) async {
    return (await tester.runAsync(() async {
      final db = AppDatabase.inMemory();
      await db.ensureInitialized();
      final settingsRepo = SettingsRepository(db);
      if (languageCode != null) {
        await settingsRepo.updateLanguage(languageCode);
      }
      await settingsRepo.updateDisplayOptions(textScale: textScale);
      return db;
    }))!;
  }

  /// Advances FakeAsync with a non-null Duration so Drift's internal
  /// `Timer(Duration.zero)` stream query callbacks fire cleanly without
  /// hanging on `CircularProgressIndicator`'s infinite animation.
  Future<void> pumpDriftFrames(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
  }

  /// Unmounts the widget tree, advances FakeAsync to flush Drift's
  /// `StreamQueryStore.markAsClosed` zero-duration timer, then closes the DB.
  Future<void> disposeTreeAndCloseDb(
    WidgetTester tester,
    AppDatabase db,
  ) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    await tester.runAsync(db.close);
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('first launch asks for language and switches into Bisaya shell',
      (tester) async {
    final db = await createDb(tester);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          photoStorageProvider.overrideWithValue(
            PhotoStorageService(baseDirectory: tempDir),
          ),
        ],
        child: const SariSariApp(),
      ),
    );
    await pumpDriftFrames(tester);

    expect(find.byKey(const ValueKey('lang_option_ceb')), findsOneWidget);
    expect(find.byKey(const ValueKey('lang_option_en')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('lang_continue_btn')));
    await pumpDriftFrames(tester);

    // Now in Bisaya AppShell
    expect(find.text('Ibaligya'), findsWidgets);
    expect(find.text('Mga Paninda'), findsWidgets);
    expect(find.text('Report'), findsWidgets);
    expect(find.text('Settings'), findsWidgets);

    await disposeTreeAndCloseDb(tester, db);
  });

  testWidgets(
      'Cebuano fallback delegates support Material DatePicker without crashing',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ceb'),
        supportedLocales: SariSariApp.supportedLocales,
        localizationsDelegates: SariSariApp.localizationsDelegates,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () {
                  showDatePicker(
                    context: context,
                    initialDate: DateTime(2026, 12, 23),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                },
                child: const Text('Open Date'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Date'));
    await tester.pumpAndSettle();

    expect(find.text('KANSELA'), findsOneWidget);
    expect(find.text('OK'), findsOneWidget);
  });

  testWidgets(
      'Shell renders cleanly across en/ceb, 85%/160% text scales, and phone/tablet/desktop widths',
      (tester) async {
    final viewports = <String, Size>{
      'phone': const Size(360, 640),
      'tablet': const Size(800, 1024),
      'desktop': const Size(1280, 800),
    };
    const languages = ['en', 'ceb'];
    const scales = [0.85, 1.60];

    final overflowErrors = <FlutterErrorDetails>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      overflowErrors.add(details);
    };
    addTearDown(() {
      FlutterError.onError = previousOnError;
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    for (final entry in viewports.entries) {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = entry.value;

      for (final lang in languages) {
        for (final scale in scales) {
          final db = await createDb(
            tester,
            languageCode: lang,
            textScale: scale,
          );
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                appDatabaseProvider.overrideWithValue(db),
                photoStorageProvider.overrideWithValue(
                  PhotoStorageService(baseDirectory: tempDir),
                ),
              ],
              child: const SariSariApp(),
            ),
          );
          await pumpDriftFrames(tester);

          // Verify bottom nav on phone vs side nav on tablet/desktop
          if (entry.key == 'phone') {
            expect(find.byKey(const ValueKey('nav_bottom_0')), findsOneWidget);
          } else {
            expect(find.byKey(const ValueKey('nav_side_0')), findsOneWidget);
          }

          await disposeTreeAndCloseDb(tester, db);
        }
      }
    }

    expect(
      overflowErrors,
      isEmpty,
      reason: overflowErrors.map((e) => e.exceptionAsString()).join('\n'),
    );
  });
}

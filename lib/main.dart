import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'data/db/app_database.dart';
import 'data/services/photo_storage_service.dart';
import 'state/app_providers.dart';
import 'state/sync_provider.dart';
import 'sync/android_foreground_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AndroidForegroundSyncService.init();

  final supportDir = await getApplicationSupportDirectory();
  await supportDir.create(recursive: true);

  final dbFile = File(
    p.join(supportDir.path, AppDatabase.defaultDatabaseFileName),
  );
  final db = AppDatabase.forFile(dbFile);
  await db.ensureInitialized();

  final photoStorage = PhotoStorageService(baseDirectory: supportDir);
  final syncController = LocalSyncController(
    db: db,
    photoStorage: photoStorage,
  );
  // Resume saved Main Phone server or Helper auto-reconnect automatically.
  await syncController.resumeIfConfigured();

  runApp(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        photoStorageProvider.overrideWithValue(photoStorage),
        localSyncControllerProvider.overrideWithValue(syncController),
      ],
      child: const SariSariApp(),
    ),
  );
}

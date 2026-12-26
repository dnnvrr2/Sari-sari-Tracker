import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/photo_picker_service.dart';
import '../data/db/app_database.dart';
import '../data/models/item_with_stock.dart';
import '../data/repositories/categories_repository.dart';
import '../data/repositories/items_repository.dart';
import '../data/repositories/sales_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/services/backup_service.dart';
import '../data/services/photo_storage_service.dart';

/// Core database provider. Must be overridden in `main.dart` and tests.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('appDatabaseProvider must be overridden at startup');
});

/// Core photo storage provider. Must be overridden in `main.dart` and tests.
final photoStorageProvider = Provider<PhotoStorageService>((ref) {
  throw UnimplementedError(
    'photoStorageProvider must be overridden at startup',
  );
});

final photoPickerProvider = Provider<PhotoPickerService>((ref) {
  return PhotoPickerService();
});

final backupServiceProvider = Provider<BackupService>((ref) {
  return const BackupService();
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(appDatabaseProvider));
});

final categoriesRepositoryProvider = Provider<CategoriesRepository>((ref) {
  return CategoriesRepository(ref.watch(appDatabaseProvider));
});

final itemsRepositoryProvider = Provider<ItemsRepository>((ref) {
  return ItemsRepository(ref.watch(appDatabaseProvider));
});

final salesRepositoryProvider = Provider<SalesRepository>((ref) {
  return SalesRepository(ref.watch(appDatabaseProvider));
});

final deviceSettingsProvider = StreamProvider<DeviceSettingsTableData>((ref) {
  return ref.watch(settingsRepositoryProvider).watchDeviceSettings();
});

final storeProfileProvider = StreamProvider<StoreProfile>((ref) {
  return ref.watch(settingsRepositoryProvider).watchStoreProfile();
});

final activeCategoriesProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(categoriesRepositoryProvider).watchActiveCategories();
});

final activeItemsProvider = StreamProvider<List<ItemWithStock>>((ref) {
  return ref.watch(itemsRepositoryProvider).watchActiveItemsWithStock();
});

final deletedItemsProvider = StreamProvider<List<ItemWithStock>>((ref) {
  return ref.watch(itemsRepositoryProvider).watchDeletedItemsWithStock();
});

/// Active top-level tab index: 0 = Sell, 1 = Items, 2 = Report, 3 = Settings.
final selectedNavIndexProvider = StateProvider<int>((ref) => 0);

import 'package:drift/drift.dart';

import '../../core/utils/uuid_utils.dart';
import '../db/app_database.dart';
import '../services/sync_change_recorder.dart';

class CategoriesRepository {
  CategoriesRepository(this._db) : _recorder = SyncChangeRecorder(_db);

  final AppDatabase _db;
  final SyncChangeRecorder _recorder;

  Stream<List<Category>> watchActiveCategories() {
    return (_db.select(_db.categories)
          ..where((t) => t.isDeleted.equals(false))
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.name),
          ]))
        .watch();
  }

  Future<List<Category>> getActiveCategories() {
    return (_db.select(_db.categories)
          ..where((t) => t.isDeleted.equals(false))
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.name),
          ]))
        .get();
  }

  Future<Category?> getCategoryById(String id) {
    return (_db.select(_db.categories)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  /// Creates a custom user category with a chosen icon key.
  Future<Category> createCustomCategory({
    required String name,
    required String iconKey,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Category name cannot be empty.');
    }

    return _db.transaction(() async {
      final settings = await (_db.select(_db.deviceSettingsTable)
            ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
          .getSingle();
      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
      final id = UuidUtils.newId();

      final payload = <String, Object?>{
        'id': id,
        'name': trimmed,
        'icon_key': iconKey,
        'is_built_in': false,
        'built_in_key': null,
        'sort_order': 200,
        'is_deleted': false,
        'deleted_at': null,
        'device_id': settings.deviceId,
        'created_at': nowMs,
        'updated_at': nowMs,
      };
      final seq = await _recorder.recordLocalMutation(
        settings: settings,
        entityType: 'category',
        entityId: id,
        payload: payload,
      );

      await _db.into(_db.categories).insert(
            CategoriesCompanion.insert(
              id: id,
              name: trimmed,
              iconKey: iconKey,
              isBuiltIn: const Value(false),
              sortOrder: const Value(200),
              deviceId: settings.deviceId,
              createdAt: nowMs,
              updatedAt: nowMs,
              serverSeq: Value(seq ?? 0),
            ),
          );

      return (_db.select(_db.categories)..where((t) => t.id.equals(id)))
          .getSingle();
    });
  }

  Future<void> updateCustomCategory({
    required String id,
    required String name,
    required String iconKey,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Category name cannot be empty.');
    }

    await _db.transaction(() async {
      final existing = await getCategoryById(id);
      if (existing == null || existing.isBuiltIn) {
        throw StateError('Only custom categories can be edited.');
      }
      final settings = await (_db.select(_db.deviceSettingsTable)
            ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
          .getSingle();
      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;

      final payload = <String, Object?>{
        'id': id,
        'name': trimmed,
        'icon_key': iconKey,
        'is_built_in': false,
        'built_in_key': null,
        'sort_order': existing.sortOrder,
        'is_deleted': existing.isDeleted,
        'deleted_at': existing.deletedAt,
        'device_id': settings.deviceId,
        'created_at': existing.createdAt,
        'updated_at': nowMs,
      };
      final seq = await _recorder.recordLocalMutation(
        settings: settings,
        entityType: 'category',
        entityId: id,
        baseServerSeq: existing.serverSeq,
        payload: payload,
      );

      await (_db.update(_db.categories)..where((t) => t.id.equals(id))).write(
        CategoriesCompanion(
          name: Value(trimmed),
          iconKey: Value(iconKey),
          deviceId: Value(settings.deviceId),
          updatedAt: Value(nowMs),
          serverSeq: seq != null ? Value(seq) : const Value.absent(),
        ),
      );
    });
  }

  /// Soft-deletes a custom category. Built-in categories cannot be deleted.
  Future<void> softDeleteCustomCategory(String id) async {
    await _db.transaction(() async {
      final existing = await getCategoryById(id);
      if (existing == null || existing.isBuiltIn) {
        throw StateError('Built-in categories cannot be deleted.');
      }
      final settings = await (_db.select(_db.deviceSettingsTable)
            ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
          .getSingle();
      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;

      final payload = <String, Object?>{
        'id': id,
        'name': existing.name,
        'icon_key': existing.iconKey,
        'is_built_in': false,
        'built_in_key': null,
        'sort_order': existing.sortOrder,
        'is_deleted': true,
        'deleted_at': nowMs,
        'device_id': settings.deviceId,
        'created_at': existing.createdAt,
        'updated_at': nowMs,
      };
      final seq = await _recorder.recordLocalMutation(
        settings: settings,
        entityType: 'category',
        entityId: id,
        baseServerSeq: existing.serverSeq,
        payload: payload,
      );

      await (_db.update(_db.categories)..where((t) => t.id.equals(id))).write(
        CategoriesCompanion(
          isDeleted: const Value(true),
          deletedAt: Value(nowMs),
          deviceId: Value(settings.deviceId),
          updatedAt: Value(nowMs),
          serverSeq: seq != null ? Value(seq) : const Value.absent(),
        ),
      );
    });
  }
}

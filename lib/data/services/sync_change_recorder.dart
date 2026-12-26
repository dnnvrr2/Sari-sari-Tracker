import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/utils/uuid_utils.dart';
import '../db/app_database.dart';

/// Records local mutations into either `sync_events` (when this device is the
/// Main Phone) or `sync_outbox` (when this device is a Helper), ensuring every
/// write from Step 1 onward is sync-ready.
class SyncChangeRecorder {
  const SyncChangeRecorder(this._db);

  final AppDatabase _db;

  /// Records a mutation for [entityType]/[entityId].
  ///
  /// Returns the assigned `serverSeq` if this device is running as `'main'`,
  /// or `null` otherwise (helpers receive their `serverSeq` on Main Phone ACK).
  Future<int?> recordLocalMutation({
    required DeviceSettingsTableData settings,
    required String entityType,
    required String entityId,
    required Map<String, Object?> payload,
    int baseServerSeq = 0,
    String? photoPath,
  }) async {
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    final jsonPayload = jsonEncode(payload);

    if (settings.deviceRole == 'main') {
      final seq = await _db.into(_db.syncEvents).insert(
            SyncEventsCompanion.insert(
              eventId: UuidUtils.newId(),
              entityType: entityType,
              entityId: entityId,
              payloadJson: jsonPayload,
              originDeviceId: settings.deviceId,
              createdAt: nowMs,
            ),
          );
      return seq;
    }

    if (settings.deviceRole == 'helper') {
      await _db.into(_db.syncOutbox).insert(
            SyncOutboxCompanion.insert(
              mutationId: UuidUtils.newId(),
              entityType: entityType,
              entityId: entityId,
              baseServerSeq: Value(baseServerSeq),
              payloadJson: jsonPayload,
              photoPath: Value(photoPath),
              createdAt: nowMs,
            ),
          );
    }

    return null;
  }
}

import 'dart:async';
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../data/db/app_database.dart';
import '../data/services/photo_storage_service.dart';
import 'sync_crypto.dart';
import 'sync_engine.dart';

enum SyncConnectionStatus {
  notConnected,
  connecting,
  pendingApproval,
  waitingToSync,
  synced,
  rejected,
  keyMismatch,
}

class SyncStatusSnapshot {
  const SyncStatusSnapshot({
    required this.status,
    required this.pendingCount,
    this.connectedHost,
    this.mismatchedDeviceName,
  });

  final SyncConnectionStatus status;
  final int pendingCount;
  final String? connectedHost;
  final String? mismatchedDeviceName;

  SyncStatusSnapshot copyWith({
    SyncConnectionStatus? status,
    int? pendingCount,
    String? connectedHost,
    String? mismatchedDeviceName,
  }) {
    return SyncStatusSnapshot(
      status: status ?? this.status,
      pendingCount: pendingCount ?? this.pendingCount,
      connectedHost: connectedHost ?? this.connectedHost,
      mismatchedDeviceName: mismatchedDeviceName ?? this.mismatchedDeviceName,
    );
  }
}

/// Encrypted WebSocket sync client for Helper devices.
///
/// - Pins the Main Phone's Ed25519 public key on first connection and refuses
///   a different key unless the user explicitly resets/reconnects to a new Main Phone.
/// - Pushes local changes immediately over WebSocket when `sync_outbox` changes.
/// - Keeps changes queued in `sync_outbox` until explicitly ACKed by the Main Phone.
/// - Maintains a 20-second heartbeat (within the 15–30s requirement) and reconnects cleanly.
class HelperSyncClient {
  HelperSyncClient({
    required AppDatabase db,
    required PhotoStorageService photoStorage,
    this.heartbeatInterval = const Duration(seconds: 20),
    this.autoReconnect = true,
  })  : _db = db,
        _photoStorage = photoStorage;

  final AppDatabase _db;
  final PhotoStorageService _photoStorage;
  final Duration heartbeatInterval;
  final bool autoReconnect;

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _wsSub;
  StreamSubscription<List<SyncOutboxData>>? _outboxSub;
  EncryptedSyncSession? _session;
  Timer? _heartbeatTimer;
  Timer? _reconnectTimer;
  DateTime? _lastPongAt;

  String? _targetHost;
  int? _targetPort;
  String? _handshakeServerDeviceId;
  String? _handshakeServerPublicKey;
  bool _approved = false;
  bool _disposed = false;
  bool _syncInFlight = false;
  Completer<void>? _syncCycleCompleter;

  final _statusController = StreamController<SyncStatusSnapshot>.broadcast();
  SyncStatusSnapshot _currentStatus = const SyncStatusSnapshot(
    status: SyncConnectionStatus.notConnected,
    pendingCount: 0,
  );

  SyncStatusSnapshot get currentStatus => _currentStatus;
  Stream<SyncStatusSnapshot> get statusStream => _statusController.stream;

  /// Connects to the Main Phone at [host]:[port] and begins watching the local
  /// `sync_outbox` for immediate real-time pushes.
  Future<void> connect({
    required String host,
    required int port,
  }) async {
    _targetHost = host;
    _targetPort = port;
    _reconnectTimer?.cancel();
    await _closeSocketOnly();

    _startOutboxWatcher();
    await _openConnection(host: host, port: port);
  }

  /// Disconnects cleanly without deleting queued `sync_outbox` mutations.
  Future<void> disconnect() async {
    _reconnectTimer?.cancel();
    _heartbeatTimer?.cancel();
    await _outboxSub?.cancel();
    _outboxSub = null;
    await _closeSocketOnly();
    final pending = await _countOutbox();
    _emitStatus(
      SyncStatusSnapshot(
        status: pending > 0
            ? SyncConnectionStatus.waitingToSync
            : SyncConnectionStatus.notConnected,
        pendingCount: pending,
      ),
    );
  }

  /// Clears the pinned Main Phone public key so the user can intentionally
  /// connect to a replacement Main Phone.
  Future<void> clearPinnedMainPhone() async {
    await (_db.update(_db.deviceSettingsTable)
          ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
        .write(
      const DeviceSettingsTableCompanion(
        pairedMainDeviceId: Value(null),
        pairedMainPublicKey: Value(null),
      ),
    );
  }

  /// Triggers an immediate sync cycle (or reconnects if currently disconnected).
  Future<void> syncNow() async {
    if (_disposed) return;
    if (!_approved || _session == null) {
      if (_targetHost != null && _targetPort != null) {
        await connect(host: _targetHost!, port: _targetPort!);
      }
      return;
    }
    await _runSyncCycle();
  }

  /// Waits until the active sync cycle finishes (helpful for tests & "Sync Now").
  Future<void> waitForIdle({Duration timeout = const Duration(seconds: 5)}) async {
    final pending = _syncCycleCompleter;
    if (pending != null && !pending.isCompleted) {
      await pending.future.timeout(timeout);
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    await disconnect();
    await _statusController.close();
  }

  // -------------------------------------------------------------------------
  // Connection & handshake
  // -------------------------------------------------------------------------

  Future<void> _openConnection({
    required String host,
    required int port,
  }) async {
    final pendingCount = await _countOutbox();
    _emitStatus(
      SyncStatusSnapshot(
        status: SyncConnectionStatus.connecting,
        pendingCount: pendingCount,
        connectedHost: '$host:$port',
      ),
    );

    try {
      final settings = await _loadSettings();
      final identity = DeviceIdentity(
        deviceId: settings.deviceId,
        deviceName: settings.deviceName,
        publicKeyBase64: settings.identityPublicKey,
        privateKeyBase64: settings.identityPrivateKey,
      );

      final uri = Uri.parse('ws://$host:$port/sync');
      final channel = WebSocketChannel.connect(uri);
      await channel.ready;
      _channel = channel;

      final helloBundle = await SyncCrypto.createClientHello(identity);
      SimpleKeyPair? ephKeyPair = helloBundle.ephKeyPair;
      final clientNonce = helloBundle.clientNonce;
      var handshakeDone = false;
      Future<void> incomingQueue = Future<void>.value();

      _wsSub = channel.stream.listen(
        (dynamic raw) {
          if (raw is! String) return;
          incomingQueue = incomingQueue.then((_) async {
            try {
              if (!handshakeDone) {
                final serverHello = jsonDecode(raw) as Map<String, dynamic>;
                final latestSettings = await _loadSettings();
                final finished = await SyncCrypto.finishClientHandshake(
                  clientIdentity: identity,
                  clientEphKeyPair: ephKeyPair!,
                  clientNonce: clientNonce,
                  serverHello: serverHello,
                  pinnedMainPublicKey: latestSettings.pairedMainPublicKey,
                );
                ephKeyPair = null;
                handshakeDone = true;
                _session = finished.session;
                _handshakeServerDeviceId = finished.serverDeviceId;
                _handshakeServerPublicKey = finished.serverPublicKey;
                return;
              }

              final session = _session;
              if (session == null) return;
              final msg = await session.decryptJson(raw);
              await _handleServerMessage(msg);
            } on MainPhoneKeyMismatchException catch (e) {
              await _closeSocketOnly();
              final pending = await _countOutbox();
              _emitStatus(
                SyncStatusSnapshot(
                  status: SyncConnectionStatus.keyMismatch,
                  pendingCount: pending,
                  connectedHost: '$host:$port',
                  mismatchedDeviceName: e.receivedDeviceName,
                ),
              );
            } catch (_) {
              await _handleDisconnect();
            }
          });
        },
        onDone: _handleDisconnect,
        onError: (_) => _handleDisconnect(),
      );

      channel.sink.add(jsonEncode(helloBundle.helloMessage));
    } catch (_) {
      await _handleDisconnect();
    }
  }

  Future<void> _handleServerMessage(Map<String, dynamic> msg) async {
    final type = msg['type'] as String?;

    switch (type) {
      case 'auth_pending':
        final pending = await _countOutbox();
        _emitStatus(
          SyncStatusSnapshot(
            status: SyncConnectionStatus.pendingApproval,
            pendingCount: pending,
            connectedHost: _hostLabel,
          ),
        );
        break;

      case 'auth_rejected':
        _approved = false;
        await _closeSocketOnly();
        final pending = await _countOutbox();
        _emitStatus(
          SyncStatusSnapshot(
            status: SyncConnectionStatus.rejected,
            pendingCount: pending,
            connectedHost: _hostLabel,
          ),
        );
        break;

      case 'auth_ok':
        _approved = true;
        final serverEpoch = msg['sync_epoch_id'] as String;
        // Pin Main Phone identity + last known address on first approved connect
        await (_db.update(_db.deviceSettingsTable)
              ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
            .write(
          DeviceSettingsTableCompanion(
            pairedMainDeviceId: Value(_handshakeServerDeviceId),
            pairedMainPublicKey: Value(_handshakeServerPublicKey),
            pairedMainHost: Value(_targetHost),
            pairedMainPort: Value(_targetPort),
          ),
        );
        _startHeartbeat();

        final settings = await _loadSettings();
        if (settings.syncEpochId != serverEpoch) {
          // Fresh onboarding or post-Restore epoch change -> pull full snapshot
          await _sendEncrypted(<String, Object?>{'type': 'pull_snapshot'});
        } else {
          await _runSyncCycle();
        }
        break;

      case 'resync_required':
        await _sendEncrypted(<String, Object?>{'type': 'pull_snapshot'});
        break;

      case 'snapshot':
        final snapshot = msg['snapshot'] as Map<String, dynamic>;
        final referencedPhotos = await SyncEngine.applyFullSnapshotOnHelper(
          db: _db,
          snapshot: snapshot,
        );
        await _requestMissingPhotos(referencedPhotos);
        await _refreshSyncedStatus();
        _completeSyncCycle();
        break;

      case 'ack':
        final ackedIds =
            ((msg['mutation_ids'] as List<dynamic>?) ?? const []).cast<String>();
        if (ackedIds.isNotEmpty) {
          await (_db.delete(_db.syncOutbox)
                ..where((t) => t.mutationId.isIn(ackedIds)))
              .go();
        }
        // Now pull any changes from Main Phone or other Helpers
        final settings = await _loadSettings();
        await _sendEncrypted(<String, Object?>{
          'type': 'pull_events',
          'sync_epoch_id': settings.syncEpochId,
          'since_seq': settings.lastSyncedServerSeq,
        });
        break;

      case 'delta_events':
        final events = ((msg['events'] as List<dynamic>?) ?? const [])
            .cast<Map<String, dynamic>>();
        final photoPaths = <String>[];
        for (final event in events) {
          await SyncEngine.applyServerEventOnHelper(db: _db, eventMap: event);
          final payload = event['payload'] as Map<String, dynamic>?;
          final photoPath = payload?['photo_path'] as String?;
          if (photoPath != null && photoPath.isNotEmpty) {
            photoPaths.add(photoPath);
          }
        }
        await _requestMissingPhotos(photoPaths);
        await _refreshSyncedStatus();
        _completeSyncCycle();
        break;

      case 'event_push':
        final event = msg['event'] as Map<String, dynamic>;
        await SyncEngine.applyServerEventOnHelper(db: _db, eventMap: event);
        final payload = event['payload'] as Map<String, dynamic>?;
        final photoPath = payload?['photo_path'] as String?;
        if (photoPath != null && photoPath.isNotEmpty) {
          await _requestMissingPhotos([photoPath]);
        }
        await _refreshSyncedStatus();
        break;

      case 'photo_data':
        final relPath = msg['relative_path'] as String?;
        final dataB64 = msg['data_b64'] as String?;
        if (relPath != null && dataB64 != null) {
          await _photoStorage.savePrecompressedBytes(
            base64Decode(dataB64),
            relativePath: relPath,
          );
        }
        break;

      case 'pong':
        _lastPongAt = DateTime.now();
        break;
    }
  }

  Future<void> _runSyncCycle() async {
    if (!_approved || _session == null || _syncInFlight) return;
    _syncInFlight = true;
    _syncCycleCompleter = Completer<void>();

    try {
      final settings = await _loadSettings();
      final outbox = await (_db.select(_db.syncOutbox)
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

      if (outbox.isEmpty) {
        await _sendEncrypted(<String, Object?>{
          'type': 'pull_events',
          'sync_epoch_id': settings.syncEpochId,
          'since_seq': settings.lastSyncedServerSeq,
        });
        return;
      }

      _emitStatus(
        SyncStatusSnapshot(
          status: SyncConnectionStatus.waitingToSync,
          pendingCount: outbox.length,
          connectedHost: _hostLabel,
        ),
      );

      // Upload any local photos attached to queued item mutations first
      for (final item in outbox) {
        final photoPath = item.photoPath;
        if (photoPath != null && photoPath.isNotEmpty) {
          final file = _photoStorage.resolveFile(photoPath);
          if (file != null && await file.exists()) {
            final bytes = await file.readAsBytes();
            await _sendEncrypted(<String, Object?>{
              'type': 'photo_upload',
              'relative_path': photoPath,
              'data_b64': base64Encode(bytes),
            });
          }
        }
      }

      await _sendEncrypted(<String, Object?>{
        'type': 'push_mutations',
        'sync_epoch_id': settings.syncEpochId,
        'mutations': outbox
            .map(
              (m) => <String, Object?>{
                'mutation_id': m.mutationId,
                'entity_type': m.entityType,
                'entity_id': m.entityId,
                'base_server_seq': m.baseServerSeq,
                'payload': jsonDecode(m.payloadJson) as Map<String, dynamic>,
              },
            )
            .toList(),
      });
    } catch (_) {
      _completeSyncCycle();
      await _handleDisconnect();
    }
  }

  void _completeSyncCycle() {
    _syncInFlight = false;
    final c = _syncCycleCompleter;
    if (c != null && !c.isCompleted) {
      c.complete();
    }
    _syncCycleCompleter = null;
  }

  void _startOutboxWatcher() {
    if (_outboxSub != null) return;
    _outboxSub = _db.select(_db.syncOutbox).watch().listen((rows) {
      if (_disposed) return;
      if (rows.isNotEmpty) {
        if (_approved && _session != null) {
          _runSyncCycle();
        } else if (_currentStatus.status != SyncConnectionStatus.keyMismatch &&
            _currentStatus.status != SyncConnectionStatus.pendingApproval &&
            _currentStatus.status != SyncConnectionStatus.rejected) {
          _emitStatus(
            SyncStatusSnapshot(
              status: SyncConnectionStatus.waitingToSync,
              pendingCount: rows.length,
              connectedHost: _hostLabel,
            ),
          );
        }
      } else if (_approved) {
        _emitStatus(
          SyncStatusSnapshot(
            status: SyncConnectionStatus.synced,
            pendingCount: 0,
            connectedHost: _hostLabel,
          ),
        );
      }
    });
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _lastPongAt = DateTime.now();
    _heartbeatTimer = Timer.periodic(heartbeatInterval, (_) async {
      if (_disposed || _session == null) return;
      final lastPong = _lastPongAt;
      if (lastPong != null &&
          DateTime.now().difference(lastPong) >
              heartbeatInterval + const Duration(seconds: 12)) {
        await _handleDisconnect();
        return;
      }
      try {
        await _sendEncrypted(<String, Object?>{'type': 'ping'});
      } catch (_) {
        await _handleDisconnect();
      }
    });
  }

  Future<void> _requestMissingPhotos(List<String> photoPaths) async {
    for (final path in photoPaths.toSet()) {
      final exists = await _photoStorage.exists(path);
      if (!exists) {
        await _sendEncrypted(<String, Object?>{
          'type': 'photo_request',
          'relative_path': path,
        });
      }
    }
  }

  Future<void> _sendEncrypted(Map<String, Object?> payload) async {
    final session = _session;
    final channel = _channel;
    if (session == null || channel == null) {
      throw StateError('Sync channel is not connected.');
    }
    final frame = await session.encryptJson(payload);
    channel.sink.add(frame);
  }

  Future<void> _refreshSyncedStatus() async {
    final pending = await _countOutbox();
    _emitStatus(
      SyncStatusSnapshot(
        status: pending > 0
            ? SyncConnectionStatus.waitingToSync
            : SyncConnectionStatus.synced,
        pendingCount: pending,
        connectedHost: _hostLabel,
      ),
    );
  }

  Future<void> _handleDisconnect() async {
    _completeSyncCycle();
    await _closeSocketOnly();
    if (_disposed) return;

    if (_currentStatus.status == SyncConnectionStatus.keyMismatch ||
        _currentStatus.status == SyncConnectionStatus.rejected) {
      return;
    }

    final pending = await _countOutbox();
    _emitStatus(
      SyncStatusSnapshot(
        status: pending > 0
            ? SyncConnectionStatus.waitingToSync
            : SyncConnectionStatus.notConnected,
        pendingCount: pending,
        connectedHost: _hostLabel,
      ),
    );

    if (autoReconnect && _targetHost != null && _targetPort != null) {
      _reconnectTimer?.cancel();
      _reconnectTimer = Timer(const Duration(seconds: 4), () {
        if (!_disposed && _targetHost != null && _targetPort != null) {
          _openConnection(host: _targetHost!, port: _targetPort!);
        }
      });
    }
  }

  Future<void> _closeSocketOnly() async {
    _approved = false;
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    await _wsSub?.cancel();
    _wsSub = null;
    final ch = _channel;
    _channel = null;
    _session = null;
    if (ch != null) {
      try {
        await ch.sink.close();
      } catch (_) {
        // Ignore close errors
      }
    }
  }

  String? get _hostLabel =>
      (_targetHost != null && _targetPort != null)
          ? '$_targetHost:$_targetPort'
          : null;

  Future<int> _countOutbox() async {
    final rows = await _db.select(_db.syncOutbox).get();
    return rows.length;
  }

  Future<DeviceSettingsTableData> _loadSettings() {
    return (_db.select(_db.deviceSettingsTable)
          ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
        .getSingle();
  }

  void _emitStatus(SyncStatusSnapshot next) {
    _currentStatus = next;
    if (!_statusController.isClosed) {
      _statusController.add(next);
    }
  }
}

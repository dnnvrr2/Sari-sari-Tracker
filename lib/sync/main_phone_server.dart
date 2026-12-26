import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_web_socket/shelf_web_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../data/db/app_database.dart';
import '../data/services/photo_storage_service.dart';
import 'sync_crypto.dart';
import 'sync_engine.dart';

class PendingDeviceRequest {
  const PendingDeviceRequest({
    required this.deviceId,
    required this.deviceName,
    required this.publicKey,
  });

  final String deviceId;
  final String deviceName;
  final String publicKey;
}

class _ClientConn {
  _ClientConn({
    required this.deviceId,
    required this.deviceName,
    required this.publicKey,
    required this.channel,
    required this.session,
    required this.approved,
  });

  final String deviceId;
  final String deviceName;
  final String publicKey;
  final WebSocketChannel channel;
  final EncryptedSyncSession session;
  bool approved;

  Future<void> sendEncrypted(Map<String, Object?> payload) async {
    final frame = await session.encryptJson(payload);
    channel.sink.add(frame);
  }
}

/// Local WebSocket sync server running inside the Main Phone app using
/// `shelf` + `shelf_web_socket`.
class MainPhoneServer {
  MainPhoneServer({
    required AppDatabase db,
    required PhotoStorageService photoStorage,
  })  : _db = db,
        _photoStorage = photoStorage;

  static const int defaultPort = 45821;

  final AppDatabase _db;
  final PhotoStorageService _photoStorage;

  HttpServer? _httpServer;
  final Map<String, _ClientConn> _connections = <String, _ClientConn>{};
  final _pendingController = StreamController<PendingDeviceRequest>.broadcast();
  StreamSubscription<List<SyncEvent>>? _localEventSub;
  int _lastBroadcastSeq = 0;

  bool get isRunning => _httpServer != null;
  int? get boundPort => _httpServer?.port;
  Stream<PendingDeviceRequest> get pendingRequests => _pendingController.stream;

  int get connectedApprovedCount =>
      _connections.values.where((c) => c.approved).length;

  /// Starts the local HTTP/WebSocket server on [address]:[port].
  Future<int> start({
    InternetAddress? address,
    int port = defaultPort,
  }) async {
    if (_httpServer != null) return _httpServer!.port;

    _lastBroadcastSeq = await SyncEngine.getLatestServerSeq(_db);

    final wsHandler = webSocketHandler((WebSocketChannel channel, String? _) {
      _handleWebSocket(channel);
    });

    FutureOr<Response> router(Request request) {
      if (request.url.path == 'sync') {
        return wsHandler(request);
      }
      return Response.ok('Sari-Sari Store Local Sync');
    }

    _httpServer = await shelf_io.serve(
      router,
      address ?? InternetAddress.anyIPv4,
      port,
    );

    // Watch local sync_events so writes made on the Main Phone UI itself push
    // immediately to every connected approved Helper.
    _localEventSub = (_db.select(_db.syncEvents)
          ..orderBy([(t) => OrderingTerm.desc(t.serverSeq)])
          ..limit(25))
        .watch()
        .listen((recent) async {
      final unseen = recent
          .where((e) => e.serverSeq > _lastBroadcastSeq)
          .toList()
        ..sort((a, b) => a.serverSeq.compareTo(b.serverSeq));
      for (final event in unseen) {
        _lastBroadcastSeq = event.serverSeq;
        await _broadcastEvent(event, excludeDeviceId: event.originDeviceId);
      }
    });

    return _httpServer!.port;
  }

  /// Stops the server and closes all active Helper connections.
  Future<void> stop() async {
    await _localEventSub?.cancel();
    _localEventSub = null;

    final conns = _connections.values.toList();
    _connections.clear();
    for (final c in conns) {
      await c.channel.sink.close();
    }

    await _httpServer?.close(force: true);
    _httpServer = null;
  }

  /// Approves a pending Helper device in 1 tap ("Allow this phone?").
  Future<void> approveDevice(String deviceId) async {
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    final existing = await (_db.select(_db.pairedDevices)
          ..where((t) => t.deviceId.equals(deviceId)))
        .getSingleOrNull();
    final conn = _connections[deviceId];

    final pubKey = conn?.publicKey ?? existing?.publicKey;
    final devName = conn?.deviceName ?? existing?.deviceName ?? 'Family Phone';
    if (pubKey == null) return;

    await _db.into(_db.pairedDevices).insertOnConflictUpdate(
          PairedDevicesCompanion.insert(
            deviceId: deviceId,
            deviceName: devName,
            publicKey: pubKey,
            status: 'approved',
            approvedAt: Value(nowMs),
            lastSeenAt: Value(nowMs),
          ),
        );

    if (conn != null) {
      conn.approved = true;
      final settings = await _loadSettings();
      final latestSeq = await SyncEngine.getLatestServerSeq(_db);
      await conn.sendEncrypted(<String, Object?>{
        'type': 'auth_ok',
        'sync_epoch_id': settings.syncEpochId,
        'latest_server_seq': latestSeq,
      });
    }
  }

  /// Denies a pending device or removes a previously approved device,
  /// immediately disconnecting any open session.
  Future<void> removeOrDenyDevice(String deviceId) async {
    final existing = await (_db.select(_db.pairedDevices)
          ..where((t) => t.deviceId.equals(deviceId)))
        .getSingleOrNull();
    final conn = _connections.remove(deviceId);

    if (existing != null || conn != null) {
      await _db.into(_db.pairedDevices).insertOnConflictUpdate(
            PairedDevicesCompanion.insert(
              deviceId: deviceId,
              deviceName: conn?.deviceName ?? existing?.deviceName ?? 'Removed',
              publicKey: conn?.publicKey ?? existing?.publicKey ?? '',
              status: 'removed',
            ),
          );
    }

    if (conn != null) {
      try {
        await conn.sendEncrypted(<String, Object?>{
          'type': 'auth_rejected',
          'reason': 'removed',
        });
      } catch (_) {
        // Ignore send errors while closing
      }
      await conn.channel.sink.close();
    }
  }

  /// Notifies all connected Helpers that a Restore occurred on the Main Phone
  /// so they wipe stale records and sync fresh from the new `sync_epoch_id`.
  Future<void> notifyEpochChanged(String newEpochId) async {
    _lastBroadcastSeq = await SyncEngine.getLatestServerSeq(_db);
    for (final conn in _connections.values.toList()) {
      if (!conn.approved) continue;
      try {
        await conn.sendEncrypted(<String, Object?>{
          'type': 'resync_required',
          'sync_epoch_id': newEpochId,
        });
      } catch (_) {
        // Connection will reconnect and notice new epoch
      }
    }
  }

  /// Test helper: forcibly drops active WebSocket connections to simulate an
  /// abrupt mid-sync Wi-Fi/hotspot drop.
  Future<void> dropAllConnectionsForTest() async {
    final conns = _connections.values.toList();
    _connections.clear();
    for (final c in conns) {
      await c.channel.sink.close();
    }
  }

  Future<void> dispose() async {
    await stop();
    await _pendingController.close();
  }

  // -------------------------------------------------------------------------
  // WebSocket session handling
  // -------------------------------------------------------------------------

  void _handleWebSocket(WebSocketChannel channel) {
    _ClientConn? activeConn;
    var handshakeComplete = false;
    Future<void> messageQueue = Future<void>.value();

    channel.stream.listen(
      (dynamic raw) {
        if (raw is! String) return;
        messageQueue = messageQueue.then((_) async {
          try {
            if (!handshakeComplete) {
              final hello = jsonDecode(raw) as Map<String, dynamic>;
              final settings = await _loadSettings();
              final serverIdentity = DeviceIdentity(
                deviceId: settings.deviceId,
                deviceName: settings.deviceName,
                publicKeyBase64: settings.identityPublicKey,
                privateKeyBase64: settings.identityPrivateKey,
              );

              final result = await SyncCrypto.handleClientHelloOnServer(
                serverIdentity: serverIdentity,
                clientHello: hello,
              );

              // Send signed server_hello so both sides establish AES-256-GCM session
              channel.sink.add(jsonEncode(result.serverHelloMessage));
              handshakeComplete = true;

              final paired = await (_db.select(_db.pairedDevices)
                    ..where((t) => t.deviceId.equals(result.clientDeviceId)))
                  .getSingleOrNull();

              // Reject removed devices or approved devices presenting a changed key
              if (paired != null && paired.status == 'removed') {
                final rejectFrame = await result.session.encryptJson(
                  <String, Object?>{
                    'type': 'auth_rejected',
                    'reason': 'removed',
                  },
                );
                channel.sink.add(rejectFrame);
                await channel.sink.close();
                return;
              }
              if (paired != null &&
                  paired.status == 'approved' &&
                  paired.publicKey != result.clientPublicKey) {
                final rejectFrame = await result.session.encryptJson(
                  <String, Object?>{
                    'type': 'auth_rejected',
                    'reason': 'key_mismatch',
                  },
                );
                channel.sink.add(rejectFrame);
                await channel.sink.close();
                return;
              }

              final isApproved = paired != null &&
                  paired.status == 'approved' &&
                  paired.publicKey == result.clientPublicKey;

              // Close any previous stale connection for same deviceId
              final previous = _connections.remove(result.clientDeviceId);
              if (previous != null) {
                await previous.channel.sink.close();
              }

              final conn = _ClientConn(
                deviceId: result.clientDeviceId,
                deviceName: result.clientDeviceName,
                publicKey: result.clientPublicKey,
                channel: channel,
                session: result.session,
                approved: isApproved,
              );
              activeConn = conn;
              _connections[result.clientDeviceId] = conn;

              final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
              if (isApproved) {
                await (_db.update(_db.pairedDevices)
                      ..where((t) => t.deviceId.equals(result.clientDeviceId)))
                    .write(
                  PairedDevicesCompanion(
                    deviceName: Value(result.clientDeviceName),
                    lastSeenAt: Value(nowMs),
                  ),
                );
                final latestSeq = await SyncEngine.getLatestServerSeq(_db);
                await conn.sendEncrypted(<String, Object?>{
                  'type': 'auth_ok',
                  'sync_epoch_id': settings.syncEpochId,
                  'latest_server_seq': latestSeq,
                });
              } else {
                await _db.into(_db.pairedDevices).insertOnConflictUpdate(
                      PairedDevicesCompanion.insert(
                        deviceId: result.clientDeviceId,
                        deviceName: result.clientDeviceName,
                        publicKey: result.clientPublicKey,
                        status: 'pending',
                        lastSeenAt: Value(nowMs),
                      ),
                    );
                await conn.sendEncrypted(<String, Object?>{
                  'type': 'auth_pending',
                });
                if (!_pendingController.isClosed) {
                  _pendingController.add(
                    PendingDeviceRequest(
                      deviceId: result.clientDeviceId,
                      deviceName: result.clientDeviceName,
                      publicKey: result.clientPublicKey,
                    ),
                  );
                }
              }
              return;
            }

            final conn = activeConn;
            if (conn == null) return;

            final message = await conn.session.decryptJson(raw);
            final type = message['type'] as String?;

            if (type == 'ping') {
              await conn.sendEncrypted(<String, Object?>{'type': 'pong'});
              return;
            }

            // Strictly refuse all data operations for unapproved connections
            if (!conn.approved) {
              await conn.sendEncrypted(<String, Object?>{
                'type': 'auth_rejected',
                'reason': 'not_approved',
              });
              return;
            }

            await _handleApprovedMessage(conn, message);
          } catch (_) {
            await channel.sink.close();
          }
        });
      },
      onDone: () {
        if (activeConn != null &&
            _connections[activeConn!.deviceId] == activeConn) {
          _connections.remove(activeConn!.deviceId);
        }
      },
      onError: (_) {
        if (activeConn != null &&
            _connections[activeConn!.deviceId] == activeConn) {
          _connections.remove(activeConn!.deviceId);
        }
      },
    );
  }

  Future<void> _handleApprovedMessage(
    _ClientConn conn,
    Map<String, dynamic> message,
  ) async {
    final type = message['type'] as String?;
    final settings = await _loadSettings();

    switch (type) {
      case 'push_mutations':
        final clientEpoch = message['sync_epoch_id'] as String?;
        if (clientEpoch != settings.syncEpochId) {
          await conn.sendEncrypted(<String, Object?>{
            'type': 'resync_required',
            'sync_epoch_id': settings.syncEpochId,
          });
          return;
        }

        final mutations =
            ((message['mutations'] as List<dynamic>?) ?? const [])
                .cast<Map<String, dynamic>>();
        final ackedIds = <String>[];
        var latestSeq = await SyncEngine.getLatestServerSeq(_db);

        for (final mut in mutations) {
          final mutId = mut['mutation_id'] as String;
          final entityType = mut['entity_type'] as String;
          final entityId = mut['entity_id'] as String;
          final payload = mut['payload'] as Map<String, dynamic>;

          final outcome = await SyncEngine.applyMutationOnMain(
            db: _db,
            mutationId: mutId,
            entityType: entityType,
            entityId: entityId,
            payload: payload,
            originDeviceId: conn.deviceId,
          );
          ackedIds.add(mutId);
          latestSeq = outcome.latestServerSeq;

          if (outcome.broadcastEvent != null) {
            if (outcome.broadcastEvent!.serverSeq > _lastBroadcastSeq) {
              _lastBroadcastSeq = outcome.broadcastEvent!.serverSeq;
            }
            await _broadcastEvent(
              outcome.broadcastEvent!,
              excludeDeviceId: conn.deviceId,
            );
          }
        }

        await conn.sendEncrypted(<String, Object?>{
          'type': 'ack',
          'mutation_ids': ackedIds,
          'latest_server_seq': latestSeq,
        });
        break;

      case 'pull_events':
        final clientEpoch = message['sync_epoch_id'] as String?;
        if (clientEpoch != settings.syncEpochId) {
          await conn.sendEncrypted(<String, Object?>{
            'type': 'resync_required',
            'sync_epoch_id': settings.syncEpochId,
          });
          return;
        }
        final sinceSeq = (message['since_seq'] as num?)?.toInt() ?? 0;
        final events = await SyncEngine.getEventsSince(_db, sinceSeq);
        final latestSeq = await SyncEngine.getLatestServerSeq(_db);
        await conn.sendEncrypted(<String, Object?>{
          'type': 'delta_events',
          'sync_epoch_id': settings.syncEpochId,
          'latest_server_seq': latestSeq,
          'events': events,
        });
        break;

      case 'pull_snapshot':
        final snapshot = await SyncEngine.buildFullSnapshotOnMain(_db);
        await conn.sendEncrypted(<String, Object?>{
          'type': 'snapshot',
          'snapshot': snapshot,
        });
        break;

      case 'photo_upload':
        final relPath = message['relative_path'] as String?;
        final dataB64 = message['data_b64'] as String?;
        if (relPath != null && dataB64 != null) {
          await _photoStorage.savePrecompressedBytes(
            base64Decode(dataB64),
            relativePath: relPath,
          );
          await conn.sendEncrypted(<String, Object?>{
            'type': 'photo_ack',
            'relative_path': relPath,
          });
        }
        break;

      case 'photo_request':
        final relPath = message['relative_path'] as String?;
        if (relPath != null) {
          final file = _photoStorage.resolveFile(relPath);
          if (file != null && await file.exists()) {
            final bytes = await file.readAsBytes();
            await conn.sendEncrypted(<String, Object?>{
              'type': 'photo_data',
              'relative_path': relPath,
              'data_b64': base64Encode(bytes),
            });
          }
        }
        break;
    }
  }

  Future<void> _broadcastEvent(
    SyncEvent event, {
    String? excludeDeviceId,
  }) async {
    final wire = SyncEngine.eventToWireMap(event);
    for (final conn in _connections.values.toList()) {
      if (!conn.approved) continue;
      if (excludeDeviceId != null && conn.deviceId == excludeDeviceId) continue;
      try {
        await conn.sendEncrypted(<String, Object?>{
          'type': 'event_push',
          'event': wire,
        });
      } catch (_) {
        // Stale connection will clean itself up onDone
      }
    }
  }

  Future<DeviceSettingsTableData> _loadSettings() {
    return (_db.select(_db.deviceSettingsTable)
          ..where((t) => t.id.equals(AppDatabase.singletonSettingsId)))
        .getSingle();
  }
}

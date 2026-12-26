import 'dart:async';
import 'dart:io';

import 'package:bonsoir/bonsoir.dart';

class DiscoveredMainPhone {
  const DiscoveredMainPhone({
    required this.name,
    required this.host,
    required this.port,
    required this.mainDeviceId,
  });

  final String name;
  final String host;
  final int port;
  final String mainDeviceId;
}

/// Zero-config LAN/hotspot mDNS advertising and discovery using `bonsoir`
/// (`_sarisarisync._tcp`). Fails gracefully in environments without mDNS.
class MdnsDiscoveryService {
  static const String serviceType = '_sarisarisync._tcp';

  BonsoirBroadcast? _broadcast;
  BonsoirDiscovery? _discovery;
  StreamSubscription<BonsoirDiscoveryEvent>? _discoverySub;

  final Map<String, DiscoveredMainPhone> _found =
      <String, DiscoveredMainPhone>{};
  final _foundController =
      StreamController<List<DiscoveredMainPhone>>.broadcast();

  Stream<List<DiscoveredMainPhone>> get discoveredDevices =>
      _foundController.stream;
  List<DiscoveredMainPhone> get currentDevices => _found.values.toList();

  Future<void> startBroadcast({
    required String storeName,
    required String mainDeviceId,
    required int port,
  }) async {
    await stopBroadcast();
    try {
      final service = BonsoirService(
        name: storeName.trim().isEmpty ? 'Sari-Sari Store' : storeName.trim(),
        type: serviceType,
        port: port,
        attributes: <String, String>{
          'main_id': mainDeviceId,
          'v': '1',
        },
      );
      _broadcast = BonsoirBroadcast(service: service);
      await _broadcast!.ready;
      await _broadcast!.start();
    } catch (_) {
      // Fall back quietly; user can still use manual IP:port in Advanced.
    }
  }

  Future<void> stopBroadcast() async {
    try {
      await _broadcast?.stop();
    } catch (_) {
      // Ignore stop errors
    }
    _broadcast = null;
  }

  Future<void> startDiscovery() async {
    await stopDiscovery();
    try {
      _discovery = BonsoirDiscovery(type: serviceType);
      await _discovery!.ready;
      _discoverySub = _discovery!.eventStream?.listen((event) {
        final service = event.service;
        if (service == null) return;
        if (event.type == BonsoirDiscoveryEventType.discoveryServiceFound) {
          service.resolve(_discovery!.serviceResolver);
        } else if (event.type ==
                BonsoirDiscoveryEventType.discoveryServiceResolved &&
            service is ResolvedBonsoirService) {
          final host = service.host;
          if (host != null && host.isNotEmpty) {
            final mainId = service.attributes['main_id'] ?? service.name;
            _found[mainId] = DiscoveredMainPhone(
              name: service.name,
              host: host,
              port: service.port,
              mainDeviceId: mainId,
            );
            if (!_foundController.isClosed) {
              _foundController.add(_found.values.toList());
            }
          }
        } else if (event.type ==
            BonsoirDiscoveryEventType.discoveryServiceLost) {
          final mainId = service.attributes['main_id'] ?? service.name;
          _found.remove(mainId);
          if (!_foundController.isClosed) {
            _foundController.add(_found.values.toList());
          }
        }
      });
      await _discovery!.start();
    } catch (_) {
      // Fall back quietly to manual IP:port in Advanced.
    }
  }

  Future<void> stopDiscovery() async {
    await _discoverySub?.cancel();
    _discoverySub = null;
    try {
      await _discovery?.stop();
    } catch (_) {
      // Ignore stop errors
    }
    _discovery = null;
    _found.clear();
  }

  /// Helper for displaying this Main Phone's local IPv4 addresses in Settings
  /// (useful for the Advanced manual address fallback).
  static Future<List<String>> getLocalIpv4Addresses() async {
    final ips = <String>[];
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          if (!addr.isLoopback) {
            ips.add(addr.address);
          }
        }
      }
    } catch (_) {
      // Ignore interface query failures
    }
    return ips;
  }

  Future<void> dispose() async {
    await stopBroadcast();
    await stopDiscovery();
    await _foundController.close();
  }
}

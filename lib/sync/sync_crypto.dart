import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

class SyncHandshakeException implements Exception {
  const SyncHandshakeException(this.message);
  final String message;
  @override
  String toString() => message;
}

class MainPhoneKeyMismatchException implements Exception {
  const MainPhoneKeyMismatchException({
    required this.expectedPublicKey,
    required this.receivedPublicKey,
    required this.receivedDeviceName,
  });

  final String expectedPublicKey;
  final String receivedPublicKey;
  final String receivedDeviceName;

  @override
  String toString() =>
      'Main Phone public key mismatch (received from $receivedDeviceName).';
}

/// Device long-term Ed25519 identity loaded from `device_settings`.
class DeviceIdentity {
  const DeviceIdentity({
    required this.deviceId,
    required this.deviceName,
    required this.publicKeyBase64,
    required this.privateKeyBase64,
  });

  final String deviceId;
  final String deviceName;
  final String publicKeyBase64;
  final String privateKeyBase64;

  SimpleKeyPairData toKeyPairData() {
    return SimpleKeyPairData(
      base64Decode(privateKeyBase64),
      publicKey: SimplePublicKey(
        base64Decode(publicKeyBase64),
        type: KeyPairType.ed25519,
      ),
      type: KeyPairType.ed25519,
    );
  }
}

/// Authenticated encrypted WebSocket frame session using AES-256-GCM with
/// separate directional keys and monotonic 96-bit counter nonces.
class EncryptedSyncSession {
  EncryptedSyncSession({
    required SecretKey sendKey,
    required SecretKey recvKey,
  })  : _sendKey = sendKey,
        _recvKey = recvKey;

  final SecretKey _sendKey;
  final SecretKey _recvKey;
  final AesGcm _aesGcm = AesGcm.with256bits();

  int _sendCounter = 0;
  int _recvCounter = 0;

  Future<String> encryptJson(Map<String, Object?> payload) async {
    final counter = _sendCounter++;
    final nonce = _counterNonce(counter);
    final plaintext = utf8.encode(jsonEncode(payload));
    final secretBox = await _aesGcm.encrypt(
      plaintext,
      secretKey: _sendKey,
      nonce: nonce,
    );
    return jsonEncode(<String, Object?>{
      'c': counter,
      'd': base64Encode(secretBox.cipherText),
      'm': base64Encode(secretBox.mac.bytes),
    });
  }

  Future<Map<String, dynamic>> decryptJson(String rawFrame) async {
    final decoded = jsonDecode(rawFrame);
    if (decoded is! Map<String, dynamic>) {
      throw const SyncHandshakeException('Malformed encrypted frame.');
    }
    final counter = (decoded['c'] as num?)?.toInt();
    final cipherB64 = decoded['d'] as String?;
    final macB64 = decoded['m'] as String?;
    if (counter == null || cipherB64 == null || macB64 == null) {
      throw const SyncHandshakeException('Incomplete encrypted frame.');
    }
    if (counter != _recvCounter) {
      throw const SyncHandshakeException('Out-of-order or replayed frame.');
    }
    _recvCounter++;

    final secretBox = SecretBox(
      base64Decode(cipherB64),
      nonce: _counterNonce(counter),
      mac: Mac(base64Decode(macB64)),
    );
    final clearBytes = await _aesGcm.decrypt(secretBox, secretKey: _recvKey);
    final payload = jsonDecode(utf8.decode(clearBytes));
    if (payload is! Map<String, dynamic>) {
      throw const SyncHandshakeException('Decrypted payload is not an object.');
    }
    return payload;
  }

  static Uint8List _counterNonce(int counter) {
    final bytes = Uint8List(12);
    final data = ByteData.sublistView(bytes);
    // Write 64-bit big-endian counter into the last 8 bytes of the 12-byte nonce
    data.setUint32(4, (counter >> 32) & 0xFFFFFFFF);
    data.setUint32(8, counter & 0xFFFFFFFF);
    return bytes;
  }
}

/// Simple, well-founded authenticated key exchange:
/// Ephemeral X25519 ECDH + Ed25519 signatures + HKDF-SHA256 -> AES-256-GCM.
class SyncCrypto {
  const SyncCrypto._();

  static final Ed25519 _ed25519 = Ed25519();
  static final X25519 _x25519 = X25519();
  static final Hkdf _hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 64);
  static final Random _secureRandom = Random.secure();

  static String randomNonceBase64([int length = 16]) {
    final bytes = Uint8List.fromList(
      List<int>.generate(length, (_) => _secureRandom.nextInt(256)),
    );
    return base64Encode(bytes);
  }

  /// Creates the Helper's initial `hello` message and returns `(messageJson, ephKeyPair, clientNonce)`.
  static Future<({
    Map<String, Object?> helloMessage,
    SimpleKeyPair ephKeyPair,
    String clientNonce,
  })> createClientHello(DeviceIdentity identity) async {
    final ephKeyPair = await _x25519.newKeyPair();
    final ephPublic = await ephKeyPair.extractPublicKey();
    final ephPubB64 = base64Encode(ephPublic.bytes);
    final clientNonce = randomNonceBase64();

    final transcript = utf8.encode(
      'sari-sync-v1|client|${identity.deviceId}|$ephPubB64|$clientNonce',
    );
    final sig = await _ed25519.sign(
      transcript,
      keyPair: identity.toKeyPairData(),
    );

    return (
      helloMessage: <String, Object?>{
        'type': 'hello',
        'device_id': identity.deviceId,
        'device_name': identity.deviceName,
        'identity_public_key': identity.publicKeyBase64,
        'eph_public_key': ephPubB64,
        'nonce': clientNonce,
        'sig': base64Encode(sig.bytes),
      },
      ephKeyPair: ephKeyPair,
      clientNonce: clientNonce,
    );
  }

  /// Verifies the Helper's `hello`, creates `server_hello`, and derives the
  /// Main Phone's [EncryptedSyncSession].
  static Future<({
    Map<String, Object?> serverHelloMessage,
    EncryptedSyncSession session,
    String clientDeviceId,
    String clientDeviceName,
    String clientPublicKey,
  })> handleClientHelloOnServer({
    required DeviceIdentity serverIdentity,
    required Map<String, dynamic> clientHello,
  }) async {
    if (clientHello['type'] != 'hello') {
      throw const SyncHandshakeException('Expected client hello.');
    }
    final clientDeviceId = clientHello['device_id'] as String?;
    final clientDeviceName = clientHello['device_name'] as String?;
    final clientIdentityPubB64 = clientHello['identity_public_key'] as String?;
    final clientEphPubB64 = clientHello['eph_public_key'] as String?;
    final clientNonce = clientHello['nonce'] as String?;
    final clientSigB64 = clientHello['sig'] as String?;

    if (clientDeviceId == null ||
        clientDeviceName == null ||
        clientIdentityPubB64 == null ||
        clientEphPubB64 == null ||
        clientNonce == null ||
        clientSigB64 == null) {
      throw const SyncHandshakeException('Incomplete client hello.');
    }

    // Verify client's Ed25519 signature over its ephemeral key + nonce
    final clientPubKey = SimplePublicKey(
      base64Decode(clientIdentityPubB64),
      type: KeyPairType.ed25519,
    );
    final clientTranscript = utf8.encode(
      'sari-sync-v1|client|$clientDeviceId|$clientEphPubB64|$clientNonce',
    );
    final validClientSig = await _ed25519.verify(
      clientTranscript,
      signature: Signature(base64Decode(clientSigB64), publicKey: clientPubKey),
    );
    if (!validClientSig) {
      throw const SyncHandshakeException('Invalid client signature.');
    }

    // Generate server ephemeral X25519 keypair and sign full transcript
    final serverEphKeyPair = await _x25519.newKeyPair();
    final serverEphPub = await serverEphKeyPair.extractPublicKey();
    final serverEphPubB64 = base64Encode(serverEphPub.bytes);
    final serverNonce = randomNonceBase64();

    final serverTranscript = utf8.encode(
      'sari-sync-v1|server|${serverIdentity.deviceId}|$serverEphPubB64|$clientEphPubB64|$clientNonce|$serverNonce',
    );
    final serverSig = await _ed25519.sign(
      serverTranscript,
      keyPair: serverIdentity.toKeyPairData(),
    );

    final sharedSecret = await _x25519.sharedSecretKey(
      keyPair: serverEphKeyPair,
      remotePublicKey: SimplePublicKey(
        base64Decode(clientEphPubB64),
        type: KeyPairType.x25519,
      ),
    );

    final keys = await _deriveDirectionalKeys(
      sharedSecret: sharedSecret,
      clientNonce: clientNonce,
      serverNonce: serverNonce,
      clientIdentityPubB64: clientIdentityPubB64,
      serverIdentityPubB64: serverIdentity.publicKeyBase64,
    );

    // Server sends on s2cKey and receives on c2sKey
    final session = EncryptedSyncSession(
      sendKey: keys.s2cKey,
      recvKey: keys.c2sKey,
    );

    return (
      serverHelloMessage: <String, Object?>{
        'type': 'server_hello',
        'device_id': serverIdentity.deviceId,
        'device_name': serverIdentity.deviceName,
        'identity_public_key': serverIdentity.publicKeyBase64,
        'eph_public_key': serverEphPubB64,
        'nonce': serverNonce,
        'sig': base64Encode(serverSig.bytes),
      },
      session: session,
      clientDeviceId: clientDeviceId,
      clientDeviceName: clientDeviceName,
      clientPublicKey: clientIdentityPubB64,
    );
  }

  /// Verifies the Main Phone's `server_hello`, checks the pinned Main Phone
  /// public key if already saved, and derives the Helper's [EncryptedSyncSession].
  static Future<({
    EncryptedSyncSession session,
    String serverDeviceId,
    String serverDeviceName,
    String serverPublicKey,
  })> finishClientHandshake({
    required DeviceIdentity clientIdentity,
    required SimpleKeyPair clientEphKeyPair,
    required String clientNonce,
    required Map<String, dynamic> serverHello,
    String? pinnedMainPublicKey,
  }) async {
    if (serverHello['type'] != 'server_hello') {
      throw const SyncHandshakeException('Expected server_hello.');
    }
    final serverDeviceId = serverHello['device_id'] as String?;
    final serverDeviceName = serverHello['device_name'] as String?;
    final serverIdentityPubB64 = serverHello['identity_public_key'] as String?;
    final serverEphPubB64 = serverHello['eph_public_key'] as String?;
    final serverNonce = serverHello['nonce'] as String?;
    final serverSigB64 = serverHello['sig'] as String?;

    if (serverDeviceId == null ||
        serverDeviceName == null ||
        serverIdentityPubB64 == null ||
        serverEphPubB64 == null ||
        serverNonce == null ||
        serverSigB64 == null) {
      throw const SyncHandshakeException('Incomplete server_hello.');
    }

    // Enforce pinned Main Phone key before completing key derivation
    if (pinnedMainPublicKey != null &&
        pinnedMainPublicKey.isNotEmpty &&
        pinnedMainPublicKey != serverIdentityPubB64) {
      throw MainPhoneKeyMismatchException(
        expectedPublicKey: pinnedMainPublicKey,
        receivedPublicKey: serverIdentityPubB64,
        receivedDeviceName: serverDeviceName,
      );
    }

    final clientEphPub = await clientEphKeyPair.extractPublicKey();
    final clientEphPubB64 = base64Encode(clientEphPub.bytes);

    final serverPubKey = SimplePublicKey(
      base64Decode(serverIdentityPubB64),
      type: KeyPairType.ed25519,
    );
    final serverTranscript = utf8.encode(
      'sari-sync-v1|server|$serverDeviceId|$serverEphPubB64|$clientEphPubB64|$clientNonce|$serverNonce',
    );
    final validServerSig = await _ed25519.verify(
      serverTranscript,
      signature: Signature(base64Decode(serverSigB64), publicKey: serverPubKey),
    );
    if (!validServerSig) {
      throw const SyncHandshakeException('Invalid server signature.');
    }

    final sharedSecret = await _x25519.sharedSecretKey(
      keyPair: clientEphKeyPair,
      remotePublicKey: SimplePublicKey(
        base64Decode(serverEphPubB64),
        type: KeyPairType.x25519,
      ),
    );

    final keys = await _deriveDirectionalKeys(
      sharedSecret: sharedSecret,
      clientNonce: clientNonce,
      serverNonce: serverNonce,
      clientIdentityPubB64: clientIdentity.publicKeyBase64,
      serverIdentityPubB64: serverIdentityPubB64,
    );

    // Client sends on c2sKey and receives on s2cKey
    final session = EncryptedSyncSession(
      sendKey: keys.c2sKey,
      recvKey: keys.s2cKey,
    );

    return (
      session: session,
      serverDeviceId: serverDeviceId,
      serverDeviceName: serverDeviceName,
      serverPublicKey: serverIdentityPubB64,
    );
  }

  static Future<({SecretKey c2sKey, SecretKey s2cKey})> _deriveDirectionalKeys({
    required SecretKey sharedSecret,
    required String clientNonce,
    required String serverNonce,
    required String clientIdentityPubB64,
    required String serverIdentityPubB64,
  }) async {
    final salt = utf8.encode('$clientNonce|$serverNonce');
    final info = utf8.encode(
      'sari-sari-sync-aes256gcm|$clientIdentityPubB64|$serverIdentityPubB64',
    );
    final derived = await _hkdf.deriveKey(
      secretKey: sharedSecret,
      nonce: salt,
      info: info,
    );
    final bytes = await derived.extractBytes();
    return (
      c2sKey: SecretKey(bytes.sublist(0, 32)),
      s2cKey: SecretKey(bytes.sublist(32, 64)),
    );
  }
}

part of '../webrtc_manager.dart';

extension WebRTCTransferCryptoHelpers on WebRTCManager {
  static const int _maxSafeNonceCounter = 0xFFFF0000;

  Future<WebRTCAppLayerCryptoState> _deriveAppLayerCryptoState({
    required String transferId,
    required KeyPair localKeyPair,
    required SimplePublicKey remotePublicKey,
  }) async {
    final sharedSecret = await X25519().sharedSecretKey(
      keyPair: localKeyPair,
      remotePublicKey: remotePublicKey,
    );
    final derived = await Hkdf(
      hmac: Hmac.sha256(),
      outputLength: 64,
    ).deriveKey(
      secretKey: sharedSecret,
      nonce: utf8.encode(transferId),
      info: utf8.encode('webrtc-app-layer-secure-v1'),
    );
    final keyBytes = await derived.extractBytes();
    return WebRTCAppLayerCryptoState(
      transferId: transferId,
      encryptionKey: SecretKey(keyBytes.sublist(0, 32)),
      authKey: keyBytes.sublist(32, 64),
    );
  }

  Future<_WebRTCEncryptedPayload> _encryptJson(
    WebRTCAppLayerCryptoState cryptoState,
    Map<String, dynamic> data, {
    required String context,
  }) async {
    final nonce = _digest(cryptoState.authKey, 'json:$context').sublist(0, 12);
    return _encryptBytes(
      cryptoState,
      utf8.encode(jsonEncode(data)),
      nonce: nonce,
      aad: context,
    );
  }

  Future<Map<String, dynamic>> _decryptJson(
    WebRTCAppLayerCryptoState cryptoState,
    _WebRTCEncryptedPayload payload, {
    required String context,
  }) async {
    final decrypted = await _decryptBytes(
      cryptoState,
      payload,
      aad: context,
    );
    return Map<String, dynamic>.from(jsonDecode(utf8.decode(decrypted)) as Map);
  }

  Uint8List _generateCounterNonce(int chunkIndex) {
    final nonce = Uint8List(12);
    final bd = ByteData.sublistView(nonce);
    bd.setUint64(4, chunkIndex, Endian.big);
    return nonce;
  }

  Future<_WebRTCEncryptedPayload> _encryptChunk(
    WebRTCAppLayerCryptoState cryptoState, {
    required String transferId,
    required int chunkIndex,
    required int fileSize,
    required List<int> bytes,
  }) async {
    _throwIfNonceCounterUnsafe(chunkIndex);
    final aad = '$transferId|$chunkIndex|${bytes.length}|$fileSize';
    final nonce = _generateCounterNonce(chunkIndex);
    return _encryptBytes(
      cryptoState,
      bytes,
      nonce: nonce,
      aad: aad,
    );
  }

  Future<List<int>> _decryptChunk(
    WebRTCAppLayerCryptoState cryptoState, {
    required String transferId,
    required int chunkIndex,
    required int fileSize,
    required int plainSize,
    required _WebRTCEncryptedPayload encrypted,
  }) async {
    _throwIfNonceCounterUnsafe(chunkIndex);
    final aad = '$transferId|$chunkIndex|$plainSize|$fileSize';
    final nonce = _generateCounterNonce(chunkIndex);
    final aadBytes = utf8.encode(aad);

    if (kIsWeb) {
      return AesGcm.with256bits().decrypt(
        SecretBox(
          encrypted.cipherText,
          nonce: nonce,
          mac: Mac(encrypted.mac),
        ),
        secretKey: cryptoState.encryptionKey,
        aad: aadBytes,
      );
    }

    final keyBytes = await cryptoState.encryptionKey.extractBytes();
    final cipherText = encrypted.cipherText is Uint8List
        ? encrypted.cipherText
        : Uint8List.fromList(encrypted.cipherText);
    final macBytes = encrypted.mac is Uint8List
        ? encrypted.mac
        : Uint8List.fromList(encrypted.mac);

    return Isolate.run(() async {
      return AesGcm.with256bits().decrypt(
        SecretBox(
          cipherText,
          nonce: nonce,
          mac: Mac(macBytes),
        ),
        secretKey: SecretKey(keyBytes),
        aad: aadBytes,
      );
    });
  }

  Future<_WebRTCEncryptedPayload> _encryptBytes(
    WebRTCAppLayerCryptoState cryptoState,
    List<int> bytes, {
    required List<int> nonce,
    required String aad,
  }) async {
    final aadBytes = utf8.encode(aad);
    if (kIsWeb) {
      final box = await AesGcm.with256bits().encrypt(
        bytes,
        secretKey: cryptoState.encryptionKey,
        nonce: nonce,
        aad: aadBytes,
      );
      return _WebRTCEncryptedPayload(
        nonce: box.nonce,
        cipherText: box.cipherText,
        mac: box.mac.bytes,
      );
    }

    final keyBytes = await cryptoState.encryptionKey.extractBytes();
    final bytesToSend = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
    final nonceToSend = nonce is Uint8List ? nonce : Uint8List.fromList(nonce);

    return Isolate.run(() async {
      final box = await AesGcm.with256bits().encrypt(
        bytesToSend,
        secretKey: SecretKey(keyBytes),
        nonce: nonceToSend,
        aad: aadBytes,
      );
      return _WebRTCEncryptedPayload(
        nonce: box.nonce,
        cipherText: box.cipherText,
        mac: box.mac.bytes,
      );
    });
  }

  Future<List<int>> _decryptBytes(
    WebRTCAppLayerCryptoState cryptoState,
    _WebRTCEncryptedPayload payload, {
    required String aad,
  }) async {
    final aadBytes = utf8.encode(aad);
    if (kIsWeb) {
      return AesGcm.with256bits().decrypt(
        SecretBox(
          payload.cipherText,
          nonce: payload.nonce,
          mac: Mac(payload.mac),
        ),
        secretKey: cryptoState.encryptionKey,
        aad: aadBytes,
      );
    }

    final keyBytes = await cryptoState.encryptionKey.extractBytes();
    final cipherText = payload.cipherText is Uint8List
        ? payload.cipherText
        : Uint8List.fromList(payload.cipherText);
    final nonce = payload.nonce is Uint8List
        ? payload.nonce
        : Uint8List.fromList(payload.nonce);
    final macBytes = payload.mac is Uint8List
        ? payload.mac
        : Uint8List.fromList(payload.mac);

    return Isolate.run(() async {
      return AesGcm.with256bits().decrypt(
        SecretBox(
          cipherText,
          nonce: nonce,
          mac: Mac(macBytes),
        ),
        secretKey: SecretKey(keyBytes),
        aad: aadBytes,
      );
    });
  }

  List<int> _digest(List<int> key, String value) {
    return legacy_crypto.Hmac(legacy_crypto.sha256, key)
        .convert(utf8.encode(value))
        .bytes;
  }

  void _throwIfNonceCounterUnsafe(int chunkIndex) {
    if (chunkIndex >= _maxSafeNonceCounter) {
      throw StateError(
        'WebRTC encryption nonce counter is near exhaustion; aborting transfer.',
      );
    }
  }

  void _resetAppLayerCrypto(
    WebRTCTransferSession session, {
    String? transferId,
  }) {
    if (transferId != null &&
        session.cryptoTransferId != null &&
        session.cryptoTransferId != transferId) {
      return;
    }
    session.cryptoState = null;
    session.pendingCryptoKeyPair = null;
    session.cryptoHandshakeCompleter = null;
    session.cryptoTransferId = null;
    session.outgoingChunkIndex = 0;
    session.incomingChunkIndex = 0;
  }

  Uint8List _encodeEncryptedChunkFrame({
    required int plainSize,
    required _WebRTCEncryptedPayload encrypted,
  }) {
    final macLen = encrypted.mac.length;
    final cipherLen = encrypted.cipherText.length;
    final result = Uint8List(4 + macLen + cipherLen);
    final bd = ByteData.sublistView(result, 0, 4);
    bd.setUint32(0, plainSize, Endian.big);
    result.setRange(4, 4 + macLen, encrypted.mac);
    result.setRange(4 + macLen, result.length, encrypted.cipherText);
    return result;
  }

  _WebRTCChunkFrame _decodeEncryptedChunkFrame(Uint8List frame) {
    if (frame.length < 20) {
      throw const FormatException('Encrypted WebRTC chunk frame is too short.');
    }
    final plainSize = ByteData.sublistView(frame, 0, 4).getUint32(0);
    return _WebRTCChunkFrame(
      plainSize: plainSize,
      payload: _WebRTCEncryptedPayload(
        nonce: const <int>[],
        cipherText: frame.sublist(20),
        mac: frame.sublist(4, 20),
      ),
    );
  }
}

class _WebRTCEncryptedPayload {
  const _WebRTCEncryptedPayload({
    required this.nonce,
    required this.cipherText,
    required this.mac,
  });

  final List<int> nonce;
  final List<int> cipherText;
  final List<int> mac;

  Map<String, dynamic> toMap() {
    return {
      'nonce': base64UrlEncode(nonce),
      'cipherText': base64UrlEncode(cipherText),
      'mac': base64UrlEncode(mac),
    };
  }
}

class _WebRTCChunkFrame {
  const _WebRTCChunkFrame({
    required this.plainSize,
    required this.payload,
  });

  final int plainSize;
  final _WebRTCEncryptedPayload payload;
}

_WebRTCEncryptedPayload _encryptedPayloadFromMap(Map<String, dynamic> data) {
  final nonce = data['nonce']?.toString();
  final cipherText = data['cipherText']?.toString();
  final mac = data['mac']?.toString();
  if (nonce == null || cipherText == null || mac == null) {
    throw const FormatException('Encrypted payload is missing fields.');
  }
  return _WebRTCEncryptedPayload(
    nonce: base64Url.decode(nonce),
    cipherText: base64Url.decode(cipherText),
    mac: base64Url.decode(mac),
  );
}

part of '../webrtc_manager.dart';

extension WebRTCTransferCrypto on WebRTCManager {
  bool _shouldUseAppLayerEncryption(WebRTCTransferSession session) {
    final myUid = (_auth ?? Get.find<AuthService>()).currentUser?.uid;
    final remoteUid = session.remoteUserId;
    if (myUid == null || remoteUid == null || remoteUid.isEmpty) {
      return false;
    }
    return myUid != remoteUid;
  }

  Future<void> _ensureOutgoingAppLayerCrypto(
    WebRTCTransferSession session, {
    required String transferId,
  }) async {
    if (!_shouldUseAppLayerEncryption(session)) {
      _resetAppLayerCrypto(session, transferId: transferId);
      return;
    }
    if (session.cryptoState?.transferId == transferId) {
      return;
    }

    final keyPair = await X25519().newKeyPair();
    final publicKey = await keyPair.extractPublicKey();
    final completer = Completer<void>();
    session.pendingCryptoKeyPair = keyPair;
    session.cryptoHandshakeCompleter = completer;
    session.cryptoTransferId = transferId;
    session.outgoingChunkIndex = 0;
    session.incomingChunkIndex = 0;

    await session.dataChannel!.send(
      RTCDataChannelMessage(
        jsonEncode({
          'type': 'crypto_init',
          'id': transferId,
          'publicKey': base64UrlEncode(publicKey.bytes),
        }),
      ),
    );
    await completer.future.timeout(const Duration(seconds: 10));
  }

  Future<void> _handleIncomingCryptoInit(
    WebRTCTransferSession session,
    Map<String, dynamic> data, {
    String? transferSessionId,
  }) async {
    final transferId = data['id']?.toString();
    final publicKeyB64 = data['publicKey']?.toString();
    if (transferId == null ||
        transferId.isEmpty ||
        publicKeyB64 == null ||
        publicKeyB64.isEmpty) {
      throw FormatException('Incoming crypto init is missing fields.');
    }
    final remotePublicKey = SimplePublicKey(
      base64Url.decode(publicKeyB64),
      type: KeyPairType.x25519,
    );
    final localKeyPair = await X25519().newKeyPair();
    final localPublicKey = await localKeyPair.extractPublicKey();
    session.cryptoState = await _deriveAppLayerCryptoState(
      transferId: transferId,
      localKeyPair: localKeyPair,
      remotePublicKey: remotePublicKey,
    );
    session.cryptoTransferId = transferId;
    session.incomingChunkIndex = 0;
    session.outgoingChunkIndex = 0;
    await session.dataChannel!.send(
      RTCDataChannelMessage(
        jsonEncode({
          'type': 'crypto_ready',
          'id': transferId,
          'publicKey': base64UrlEncode(localPublicKey.bytes),
        }),
      ),
    );
    _logTransferState(
      'crypto_ready_sent',
      transferId: transferId,
      data: {
        'transferSessionId': transferSessionId,
      },
    );
  }

  Future<void> _handleIncomingCryptoReady(
    WebRTCTransferSession session,
    Map<String, dynamic> data,
  ) async {
    final transferId = data['id']?.toString();
    final publicKeyB64 = data['publicKey']?.toString();
    final pendingKeyPair = session.pendingCryptoKeyPair;
    final completer = session.cryptoHandshakeCompleter;
    if (transferId == null ||
        transferId.isEmpty ||
        publicKeyB64 == null ||
        publicKeyB64.isEmpty ||
        pendingKeyPair == null ||
        completer == null) {
      throw FormatException('Incoming crypto ready is missing fields.');
    }
    final remotePublicKey = SimplePublicKey(
      base64Url.decode(publicKeyB64),
      type: KeyPairType.x25519,
    );
    session.cryptoState = await _deriveAppLayerCryptoState(
      transferId: transferId,
      localKeyPair: pendingKeyPair,
      remotePublicKey: remotePublicKey,
    );
    session.cryptoTransferId = transferId;
    session.pendingCryptoKeyPair = null;
    session.outgoingChunkIndex = 0;
    session.incomingChunkIndex = 0;
    if (!completer.isCompleted) {
      completer.complete();
    }
  }

  Future<Map<String, dynamic>> _decryptIncomingMetadata(
    WebRTCTransferSession session,
    Map<String, dynamic> data,
  ) async {
    final transferId = data['id']?.toString();
    final payload = data['payload'];
    final cryptoState = session.cryptoState;
    if (transferId == null ||
        transferId.isEmpty ||
        payload is! Map ||
        cryptoState == null ||
        cryptoState.transferId != transferId) {
      throw FormatException('Incoming encrypted metadata is invalid.');
    }
    final encrypted = _encryptedPayloadFromMap(Map<String, dynamic>.from(payload));
    return _decryptJson(
      cryptoState,
      encrypted,
      context: 'metadata:$transferId',
    );
  }

  Future<Map<String, dynamic>> _buildOutgoingMetadataMessage(
    WebRTCTransferSession session, {
    required String transferId,
    required String name,
    required int size,
    required bool shouldCompress,
    String? relativePath,
    String? sha256,
  }) async {
    final metadata = <String, dynamic>{
      'type': 'metadata',
      'id': transferId,
      'name': name,
      'size': size,
      'compressed': shouldCompress,
      if (relativePath != null) 'relativePath': relativePath,
      if (sha256 != null) 'sha256': sha256,
    };
    final cryptoState = session.cryptoState;
    if (cryptoState == null || cryptoState.transferId != transferId) {
      return metadata;
    }
    final encrypted = await _encryptJson(
      cryptoState,
      metadata,
      context: 'metadata:$transferId',
    );
    return {
      'type': 'metadata_encrypted',
      'id': transferId,
      'payload': encrypted.toMap(),
    };
  }

  Future<Uint8List> _buildOutgoingBinaryChunk(
    WebRTCTransferSession session, {
    required Uint8List plainChunk,
    required String transferId,
    required int fileSize,
  }) async {
    final cryptoState = session.cryptoState;
    if (cryptoState == null || cryptoState.transferId != transferId) {
      return plainChunk;
    }
    final chunkIndex = session.outgoingChunkIndex++;
    final encrypted = await _encryptChunk(
      cryptoState,
      transferId: transferId,
      chunkIndex: chunkIndex,
      fileSize: fileSize,
      bytes: plainChunk,
    );
    return _encodeEncryptedChunkFrame(
      plainSize: plainChunk.length,
      encrypted: encrypted,
    );
  }

  Future<Uint8List> _decodeIncomingBinaryChunk(
    WebRTCTransferSession session,
    Uint8List binaryMessage,
  ) async {
    final cryptoState = session.cryptoState;
    final transferId = session.incomingTransferId;
    if (cryptoState == null ||
        transferId == null ||
        cryptoState.transferId != transferId) {
      return binaryMessage;
    }
    final frame = _decodeEncryptedChunkFrame(binaryMessage);
    final chunkIndex = session.incomingChunkIndex++;
    return Uint8List.fromList(await _decryptChunk(
      cryptoState,
      transferId: transferId,
      chunkIndex: chunkIndex,
      fileSize: session.expectedSize,
      plainSize: frame.plainSize,
      encrypted: frame.payload,
    ));
  }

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

  Future<_WebRTCEncryptedPayload> _encryptChunk(
    WebRTCAppLayerCryptoState cryptoState, {
    required String transferId,
    required int chunkIndex,
    required int fileSize,
    required List<int> bytes,
  }) async {
    final aad = '$transferId|$chunkIndex|${bytes.length}|$fileSize';
    final nonce = _digest(cryptoState.authKey, 'chunk:$aad').sublist(0, 12);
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
  }) {
    final aad = '$transferId|$chunkIndex|$plainSize|$fileSize';
    final nonce = _digest(cryptoState.authKey, 'chunk:$aad').sublist(0, 12);
    return AesGcm.with256bits().decrypt(
      SecretBox(
        encrypted.cipherText,
        nonce: nonce,
        mac: Mac(encrypted.mac),
      ),
      secretKey: cryptoState.encryptionKey,
      aad: utf8.encode(aad),
    );
  }

  Future<_WebRTCEncryptedPayload> _encryptBytes(
    WebRTCAppLayerCryptoState cryptoState,
    List<int> bytes, {
    required List<int> nonce,
    required String aad,
  }) async {
    final box = await AesGcm.with256bits().encrypt(
      bytes,
      secretKey: cryptoState.encryptionKey,
      nonce: nonce,
      aad: utf8.encode(aad),
    );
    return _WebRTCEncryptedPayload(
      nonce: box.nonce,
      cipherText: box.cipherText,
      mac: box.mac.bytes,
    );
  }

  Future<List<int>> _decryptBytes(
    WebRTCAppLayerCryptoState cryptoState,
    _WebRTCEncryptedPayload payload, {
    required String aad,
  }) {
    return AesGcm.with256bits().decrypt(
      SecretBox(
        payload.cipherText,
        nonce: payload.nonce,
        mac: Mac(payload.mac),
      ),
      secretKey: cryptoState.encryptionKey,
      aad: utf8.encode(aad),
    );
  }

  List<int> _digest(List<int> key, String value) {
    return legacy_crypto.Hmac(legacy_crypto.sha256, key)
        .convert(utf8.encode(value))
        .bytes;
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
    final header = ByteData(4)..setUint32(0, plainSize);
    return Uint8List.fromList([
      ...header.buffer.asUint8List(),
      ...encrypted.mac,
      ...encrypted.cipherText,
    ]);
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

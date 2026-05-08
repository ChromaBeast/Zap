part of '../webrtc_manager.dart';

extension WebRTCTransferCrypto on WebRTCManager {
  bool _shouldUseAppLayerEncryption(WebRTCTransferSession session) {
    final myUid = (_auth ?? AppResources.find<AuthService>()).currentUser?.uid;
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
}

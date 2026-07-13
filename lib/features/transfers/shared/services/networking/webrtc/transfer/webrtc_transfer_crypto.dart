part of '../webrtc_manager.dart';

extension WebRTCTransferCrypto on WebRTCManager {
  bool _shouldUseAppLayerEncryption(WebRTCTransferSession session) {
    final myUid = (_auth ?? Zap.find<AuthService>()).currentUser?.uid;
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

    final SimpleKeyPair keyPair;
    if (session.preGeneratedCryptoKeyPair != null) {
      keyPair = session.preGeneratedCryptoKeyPair!;
      session.preGeneratedCryptoKeyPair = null;
    } else {
      keyPair = await X25519().newKeyPair();
    }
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
    // Fix W-C: Handshake timeout increased from 10 to 30 seconds
    await completer.future.timeout(const Duration(seconds: 30));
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
}

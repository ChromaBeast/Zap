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
    // Reuse the derived key only while it is still unused. The receiver resets
    // incomingChunkIndex to 0 for every `metadata` message it sees, so a retry
    // of the same transferId that kept a partially-used key would leave the
    // sender encrypting at chunk N while the receiver decrypts at chunk 0 —
    // every MAC fails and the transfer dies with `write_error`. Resetting
    // outgoingChunkIndex here instead would re-encrypt under an already-used
    // (key, nonce) pair, which is a hard AES-GCM break, so when the counter has
    // advanced we discard the key and run a fresh handshake. The ephemeral
    // X25519 keypair is regenerated per handshake, so the new key differs even
    // though HKDF's nonce (the transferId) does not.
    if (session.cryptoState?.transferId == transferId &&
        session.outgoingChunkIndex == 0) {
      session.incomingChunkIndex = 0;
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
    // Drop any partially-used key now so a failed handshake cannot leave
    // _buildOutgoingBinaryChunk encrypting under it.
    session.cryptoState?.cipherPool?.dispose();
    session.cryptoState = null;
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

  /// Puts a freshly derived key in use. False, and the key is dropped, when
  /// the connection it was agreed on has been reset since [generation].
  bool _adoptCryptoState(
    WebRTCTransferSession session,
    WebRTCAppLayerCryptoState cryptoState,
    int generation,
  ) {
    if (session.connectionGeneration != generation) {
      cryptoState.cipherPool?.dispose();
      return false;
    }
    session.cryptoState?.cipherPool?.dispose();
    session.cryptoState = cryptoState;
    return true;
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
    final generation = session.connectionGeneration;
    final localKeyPair = await X25519().newKeyPair();
    final localPublicKey = await localKeyPair.extractPublicKey();
    final cryptoState = await _deriveAppLayerCryptoState(
      transferId: transferId,
      localKeyPair: localKeyPair,
      remotePublicKey: remotePublicKey,
    );
    if (!_adoptCryptoState(session, cryptoState, generation)) return;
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
    final generation = session.connectionGeneration;
    final cryptoState = await _deriveAppLayerCryptoState(
      transferId: transferId,
      localKeyPair: pendingKeyPair,
      remotePublicKey: remotePublicKey,
    );
    if (!_adoptCryptoState(session, cryptoState, generation)) return;
    session.cryptoTransferId = transferId;
    session.pendingCryptoKeyPair = null;
    session.outgoingChunkIndex = 0;
    session.incomingChunkIndex = 0;
    if (!completer.isCompleted) {
      completer.complete();
    }
  }
}

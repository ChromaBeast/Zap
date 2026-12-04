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
    final encryptionKeyBytes = Uint8List.fromList(keyBytes.sublist(0, 32));
    final state = WebRTCAppLayerCryptoState(
      transferId: transferId,
      encryptionKey: SecretKey(encryptionKeyBytes),
      encryptionKeyBytes: encryptionKeyBytes,
      authKey: keyBytes.sublist(32, 64),
    );
    if (!kIsWeb) {
      // Spawned here rather than on first chunk: construction does not block,
      // and the handshake still has a round trip to run, so the workers are
      // warm by the time the first chunk needs one.
      // Rust AES-GCM when bundled and not remotely disabled; otherwise the
      // Dart isolate pool. Frames are identical, so peers may differ.
      state.cipherPool = createWebRTCChunkCipher(
        keyBytes: encryptionKeyBytes,
        workerCount: _chunkCipherWorkerCount(),
        allowNative: nativeCryptoAllowed(),
      );
    }
    return state;
  }

  /// Leaves one core for the platform's WebRTC/SCTP threads and the UI isolate,
  /// and caps the pool so a many-core desktop does not hold an unbounded number
  /// of in-flight chunks in memory.
  int _chunkCipherWorkerCount() {
    final usable = Platform.numberOfProcessors - 1;
    if (usable < 1) return 1;
    return usable > 4 ? 4 : usable;
  }

  /// AAD binds each frame to its transfer, position, and length, so a frame
  /// cannot be replayed at a different offset or in a different transfer.
  Uint8List _chunkAadBytes({
    required String transferId,
    required int chunkIndex,
    required int plainSize,
    required int fileSize,
  }) {
    return utf8.encoder.convert('$transferId|$chunkIndex|$plainSize|$fileSize');
  }

  Future<_WebRTCEncryptedPayload> _encryptJson(
    WebRTCAppLayerCryptoState cryptoState,
    Map<String, dynamic> data, {
    required String context,
  }) async {
    // A key can be reused when a transfer is retried, so a nonce derived
    // from the context would repeat. The nonce travels with the payload, so
    // a random one needs nothing from the peer.
    final nonce = _randomJsonNonce();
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
    // Write the counter as a big-endian uint32 into the last 4 bytes. This is
    // byte-for-byte identical to `setUint64(4, chunkIndex, Endian.big)` because
    // _throwIfNonceCounterUnsafe caps chunkIndex below 0xFFFF0000 < 2^32, so
    // bytes 4..7 are always zero — but setUint64 throws UnsupportedError on
    // dart2js, which has no 64-bit integers, and this runs before the kIsWeb
    // branches in _encryptChunk/_decryptChunk.
    bd.setUint32(8, chunkIndex, Endian.big);
    return nonce;
  }

  /// Chunk encryption fallback for platforms without a worker pool (web).
  /// Native chunks go through [WebRTCChunkCipher.encryptFrame] instead.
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

  /// Chunk decryption fallback for platforms without a worker pool (web).
  /// Native chunks go through [WebRTCChunkCipher.decryptFrame] instead.
  Future<List<int>> _decryptChunk(
    WebRTCAppLayerCryptoState cryptoState, {
    required String transferId,
    required int chunkIndex,
    required int fileSize,
    required int plainSize,
    required _WebRTCEncryptedPayload encrypted,
  }) async {
    _throwIfNonceCounterUnsafe(chunkIndex);
    final nonce = _generateCounterNonce(chunkIndex);
    return AesGcm.with256bits().decrypt(
      SecretBox(
        encrypted.cipherText,
        nonce: nonce,
        mac: Mac(encrypted.mac),
      ),
      secretKey: cryptoState.encryptionKey,
      aad: _chunkAadBytes(
        transferId: transferId,
        chunkIndex: chunkIndex,
        plainSize: plainSize,
        fileSize: fileSize,
      ),
    );
  }

  /// Used for the `metadata_encrypted` control message only — a few hundred
  /// bytes, once per transfer. Running that inline is cheaper than any form of
  /// isolate hand-off, and the previous `Isolate.run` here paid a full spawn for
  /// it.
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

  /// Counterpart to [_encryptBytes]; see the note there about running inline.
  Future<List<int>> _decryptBytes(
    WebRTCAppLayerCryptoState cryptoState,
    _WebRTCEncryptedPayload payload, {
    required String aad,
  }) async {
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
    _closeLanLinks(session);
    session.cryptoState?.cipherPool?.dispose();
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

  /// Reads the plaintext length from a wire frame header without copying the
  /// body. Used to build the AAD before handing the frame to the worker pool.
  int _readFramePlainSize(Uint8List frame) {
    if (frame.length < 20) {
      throw const FormatException('Encrypted WebRTC chunk frame is too short.');
    }
    return ByteData.sublistView(frame, 0, 4).getUint32(0);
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

  Uint8List _randomJsonNonce() {
    final random = Random.secure();
    return Uint8List.fromList(
        List<int>.generate(12, (_) => random.nextInt(256)));
  }
}

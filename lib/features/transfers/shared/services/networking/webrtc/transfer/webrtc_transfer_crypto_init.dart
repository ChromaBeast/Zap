part of '../webrtc_manager.dart';

extension WebRTCTransferCryptoInit on WebRTCManager {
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
    final encrypted =
        _encryptedPayloadFromMap(Map<String, dynamic>.from(payload));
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
    ShareContentKind contentKind = ShareContentKind.file,
    String? relativePath,
    String? sha256,
    bool hashInEnd = false,
    String? streamCompression,
  }) async {
    final metadata = <String, dynamic>{
      if (contentKind != ShareContentKind.file) 'contentKind': contentKind.name,
      'type': 'metadata',
      'id': transferId,
      'name': name,
      'size': size,
      'compressed': shouldCompress,
      if (relativePath != null) 'relativePath': relativePath,
      if (sha256 != null) 'sha256': sha256,
      if (hashInEnd) 'hashInEnd': true,
      if (streamCompression != null) 'streamCompression': streamCompression,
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
    // Assigned synchronously so callers may dispatch several chunks
    // concurrently and still frame them in order.
    final chunkIndex = session.outgoingChunkIndex++;
    final cipherPool = cryptoState.cipherPool;
    if (cipherPool != null) {
      _throwIfNonceCounterUnsafe(chunkIndex);
      return cipherPool.encryptFrame(
        plainChunk: plainChunk,
        nonce: _generateCounterNonce(chunkIndex),
        aad: _chunkAadBytes(
          transferId: transferId,
          chunkIndex: chunkIndex,
          plainSize: plainChunk.length,
          fileSize: fileSize,
        ),
      );
    }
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
    Uint8List binaryMessage, {
    WebRTCChunkCipher? cipher,
  }) async {
    final cryptoState = session.cryptoState;
    final transferId = session.incomingTransferId;
    if (cryptoState == null ||
        transferId == null ||
        cryptoState.transferId != transferId) {
      // Passing the frame through is only correct when no key is expected;
      // otherwise it is plaintext from a peer that skipped the handshake, or
      // ciphertext we cannot decrypt, and neither may reach the file.
      if (_shouldUseAppLayerEncryption(session)) {
        throw StateError('Unencrypted chunk from another account refused.');
      }
      return binaryMessage;
    }
    // Assigned synchronously so the caller may dispatch decryption on arrival
    // and still order the writes by index.
    final chunkIndex = session.incomingChunkIndex++;
    final cipherPool = cipher ?? cryptoState.cipherPool;
    if (cipherPool != null) {
      _throwIfNonceCounterUnsafe(chunkIndex);
      // Only the 4-byte length header is read here; the pool's worker takes
      // views onto the rest, so the ciphertext and MAC are never copied out.
      return cipherPool.decryptFrame(
        frame: binaryMessage,
        nonce: _generateCounterNonce(chunkIndex),
        aad: _chunkAadBytes(
          transferId: transferId,
          chunkIndex: chunkIndex,
          plainSize: _readFramePlainSize(binaryMessage),
          fileSize: session.expectedSize,
        ),
      );
    }
    final frame = _decodeEncryptedChunkFrame(binaryMessage);
    final decrypted = await _decryptChunk(
      cryptoState,
      transferId: transferId,
      chunkIndex: chunkIndex,
      fileSize: session.expectedSize,
      plainSize: frame.plainSize,
      encrypted: frame.payload,
    );
    return decrypted is Uint8List ? decrypted : Uint8List.fromList(decrypted);
  }
}

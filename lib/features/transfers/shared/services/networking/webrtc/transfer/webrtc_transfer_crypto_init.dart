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

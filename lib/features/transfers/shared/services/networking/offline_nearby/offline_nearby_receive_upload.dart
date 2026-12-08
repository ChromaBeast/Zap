part of 'offline_nearby_service.dart';

extension OfflineNearbyReceiveUpload on OfflineNearbyService {
  Future<void> _handleIncomingUpload(HttpRequest request) async {
    final requestId = request.uri.queryParameters['requestId'] ?? '';
    final transferId = request.uri.queryParameters['transferId'] ?? '';
    final session = await _verifiedSecureSession(request, requestId);
    if (session == null) return; // already answered
    final accepted = _acceptedRequests[requestId];
    final file = accepted?.fileForTransfer(transferId);
    if (accepted == null || file == null) {
      await _writeJson(
        request.response,
        HttpStatus.notFound,
        {'ok': false, 'error': 'transfer-not-accepted'},
      );
      return;
    }
    if (session.isTransferCancelled(transferId)) {
      await _respondToCancelledUpload(
        request: request,
        requestId: requestId,
        transferId: transferId,
        accepted: accepted,
        file: file,
      );
      return;
    }

    await _receiveUploadChunk(
      request,
      session,
      requestId: requestId,
      transferId: transferId,
      accepted: accepted,
      file: file,
    );
  }

  Future<void> _receiveUploadChunk(
    HttpRequest request,
    _OfflineNearbySecureSession session, {
    required String requestId,
    required String transferId,
    required _OfflineNearbyAcceptedRequest accepted,
    required _OfflineNearbyRequestFile file,
  }) async {
    final resolution = await _resolveReceiveResolution(accepted, file);
    final tempFile = File(resolution.tempPath);
    await tempFile.parent.create(recursive: true);
    final nextChunkIndex =
        await _nextChunkIndexForTemp(tempFile, file.fileSize);
    final chunkIndex =
        int.tryParse(request.headers.value('x-zap-chunk-index') ?? '') ?? -1;
    final plainSize =
        int.tryParse(request.headers.value('x-zap-plain-size') ?? '') ?? -1;
    final payload = await _readUploadPayload(
      request,
      session,
      requestId: requestId,
      transferId: transferId,
      accepted: accepted,
      file: file,
      resolution: resolution,
    );
    if (payload == null) return;
    if (_isUnexpectedChunk(
      file,
      chunkIndex: chunkIndex,
      plainSize: plainSize,
      nextChunkIndex: nextChunkIndex,
    )) {
      await _writeJson(
        request.response,
        HttpStatus.conflict,
        {'ok': false, 'error': 'unexpected-chunk'},
      );
      return;
    }

    final opened = await _openUploadedChunk(
      request,
      session,
      file,
      transferId: transferId,
      chunkIndex: chunkIndex,
      plainSize: plainSize,
      payload: payload,
    );
    if (opened == null) return;
    final deferredDigest = opened.deferredDigest;

    final writtenBytes = await _appendUploadedChunk(
      tempFile,
      transferId,
      opened.plainBytes,
    );
    _updateTransfer(
      transferId,
      status: chunkIndex > 0 ? 'Resuming…' : 'Receiving…',
      progress: file.fileSize <= 0 ? 0.0 : writtenBytes / file.fileSize,
      transferredBytes: writtenBytes,
      totalBytes: file.fileSize,
    );

    await _finishUploadedChunk(
      request,
      session,
      requestId: requestId,
      transferId: transferId,
      accepted: accepted,
      file: file,
      resolution: resolution,
      writtenBytes: writtenBytes,
      deferredDigest: deferredDigest,
    );
  }

  /// Decrypts a chunk and, on the last one of a deferred-hash file, checks
  /// its digest proof. Null when the refusal was already written.
  Future<({List<int> plainBytes, String? deferredDigest})?> _openUploadedChunk(
    HttpRequest request,
    _OfflineNearbySecureSession session,
    _OfflineNearbyRequestFile file, {
    required String transferId,
    required int chunkIndex,
    required int plainSize,
    required _OfflineNearbyEncryptedPayload payload,
  }) async {
    final plainBytes = await _decryptUploadedChunk(
      request,
      session,
      transferId: transferId,
      chunkIndex: chunkIndex,
      fileSize: file.fileSize,
      plainSize: plainSize,
      payload: payload,
    );
    if (plainBytes == null) return null;
    String? deferredDigest;
    if (file.deferredSha256 &&
        (chunkIndex + 1) * OfflineNearbyService._chunkSize >= file.fileSize) {
      final proven = await _verifyDeferredDigestProof(
        request,
        session,
        transferId,
      );
      if (!proven.valid) return null;
      deferredDigest = proven.digest;
    }
    return (plainBytes: plainBytes, deferredDigest: deferredDigest);
  }

  /// Reads the encrypted chunk body. Null when the answer was already
  /// written because the body was refused or the transfer was cancelled.
  Future<_OfflineNearbyEncryptedPayload?> _readUploadPayload(
    HttpRequest request,
    _OfflineNearbySecureSession session, {
    required String requestId,
    required String transferId,
    required _OfflineNearbyAcceptedRequest accepted,
    required _OfflineNearbyRequestFile file,
    required _OfflineNearbyReceiveResolution resolution,
  }) async {
    final _OfflineNearbyEncryptedPayload payload;
    try {
      payload = await _readEncryptedUpload(request);
    } on _OfflineNearbyUploadRequestException catch (error) {
      await _writeJson(
        request.response,
        error.statusCode,
        {'ok': false, 'error': error.errorCode},
      );
      return null;
    }
    if (session.isTransferCancelled(transferId)) {
      await _respondToCancelledUpload(
        request: request,
        requestId: requestId,
        transferId: transferId,
        accepted: accepted,
        file: file,
        resolution: resolution,
      );
      return null;
    }
    return payload;
  }

  bool _isUnexpectedChunk(
    _OfflineNearbyRequestFile file, {
    required int chunkIndex,
    required int plainSize,
    required int nextChunkIndex,
  }) {
    final expectedPlainSize =
        (file.fileSize - chunkIndex * OfflineNearbyService._chunkSize)
            .clamp(0, OfflineNearbyService._chunkSize);
    return chunkIndex != nextChunkIndex ||
        plainSize != expectedPlainSize ||
        (file.fileSize > 0 &&
            chunkIndex * OfflineNearbyService._chunkSize >= file.fileSize);
  }

  /// Writes [plainBytes] through the transfer's open append handle (opened on
  /// the first chunk) and returns the file length afterwards.
  Future<int> _appendUploadedChunk(
    File tempFile,
    String transferId,
    List<int> plainBytes,
  ) async {
    RandomAccessFile raf;
    if (_activeReceiveFiles.containsKey(transferId)) {
      raf = _activeReceiveFiles[transferId]!;
    } else {
      raf = await tempFile.open(mode: FileMode.append);
      _activeReceiveFiles[transferId] = raf;
    }
    await raf.writeFrom(plainBytes);
    return raf.length();
  }

  Future<void> _finishUploadedChunk(
    HttpRequest request,
    _OfflineNearbySecureSession session, {
    required String requestId,
    required String transferId,
    required _OfflineNearbyAcceptedRequest accepted,
    required _OfflineNearbyRequestFile file,
    required _OfflineNearbyReceiveResolution resolution,
    required int writtenBytes,
    required String? deferredDigest,
  }) async {
    try {
      if (session.isTransferCancelled(transferId)) {
        await _respondToCancelledUpload(
          request: request,
          requestId: requestId,
          transferId: transferId,
          accepted: accepted,
          file: file,
          resolution: resolution,
        );
        return;
      }
      if (writtenBytes < file.fileSize) {
        await _writeJson(
          request.response,
          HttpStatus.ok,
          {'ok': true, 'complete': false, 'receivedBytes': writtenBytes},
        );
        return;
      }

      // File is complete, flush and close the RandomAccessFile before finalization
      final activeRaf = _activeReceiveFiles.remove(transferId);
      if (activeRaf != null) {
        await activeRaf.flush();
        await activeRaf.close();
      }

      final savedPath = await _completeIncomingUpload(
        requestId,
        transferId,
        accepted,
        file,
        resolution.withDigests(expectedSha256: deferredDigest),
      );
      if (savedPath == null) {
        await _writeJson(
          request.response,
          HttpStatus.conflict,
          {'ok': false, 'error': 'cancelled'},
        );
        return;
      }
      await _writeJson(
        request.response,
        HttpStatus.ok,
        {'ok': true, 'complete': true, 'savedPath': savedPath},
      );
    } catch (e) {
      final activeRaf = _activeReceiveFiles.remove(transferId);
      if (activeRaf != null) {
        try {
          await activeRaf.close();
        } catch (_) {}
      }
      await _failIncomingUpload(transferId, accepted, file, e);
      await _writeJson(
        request.response,
        HttpStatus.internalServerError,
        {'ok': false, 'error': 'upload-failed'},
      );
    }
  }

  /// Decrypts one uploaded chunk. Null when the answer was already written
  /// because the chunk was refused.
  Future<List<int>?> _decryptUploadedChunk(
    HttpRequest request,
    _OfflineNearbySecureSession session, {
    required String transferId,
    required int chunkIndex,
    required int fileSize,
    required int plainSize,
    required _OfflineNearbyEncryptedPayload payload,
  }) async {
    List<int> plainBytes;
    try {
      plainBytes = await _decryptChunk(
        session,
        transferId,
        chunkIndex,
        fileSize,
        plainSize,
        payload,
      );
    } on _OfflineNearbySecurityException catch (error) {
      await _writeJson(
        request.response,
        HttpStatus.forbidden,
        {'ok': false, 'error': error.errorCode},
      );
      return null;
    }
    if (plainBytes.length != plainSize) {
      await _writeJson(
        request.response,
        HttpStatus.badRequest,
        {'ok': false, 'error': 'chunk-size-mismatch'},
      );
      return null;
    }
    return plainBytes;
  }

  /// Checks the final chunk's digest header against its HMAC proof. When it
  /// does not hold the refusal is already written and `valid` is false.
  Future<({bool valid, String? digest})> _verifyDeferredDigestProof(
    HttpRequest request,
    _OfflineNearbySecureSession session,
    String transferId,
  ) async {
    final digest = request.headers.value('x-zap-sha256');
    final proof = request.headers.value('x-zap-sha256-proof');
    final validDigest =
        digest != null && RegExp(r'^[0-9a-f]{64}$').hasMatch(digest);
    final expectedProof = validDigest
        ? base64UrlEncode(
            legacy_crypto.Hmac(legacy_crypto.sha256, session.authKey)
                .convert(utf8.encode('sha256:$transferId:$digest'))
                .bytes)
        : null;
    if (!validDigest || !_constantTimeEquals(proof, expectedProof)) {
      await _writeJson(request.response, HttpStatus.forbidden,
          {'ok': false, 'error': 'missing-integrity-proof'});
      return (valid: false, digest: null);
    }
    return (valid: true, digest: digest);
  }

  Future<void> _respondToCancelledUpload({
    required HttpRequest request,
    required String requestId,
    required String transferId,
    required _OfflineNearbyAcceptedRequest accepted,
    required _OfflineNearbyRequestFile file,
    _OfflineNearbyReceiveResolution? resolution,
  }) async {
    final raf = _activeReceiveFiles.remove(transferId);
    if (raf != null) {
      try {
        await raf.close();
      } catch (_) {}
    }
    await _handleNearbyCancelledReceive(
      requestId: requestId,
      transferId: transferId,
      accepted: accepted,
      file: file,
      resolution: resolution ?? await _resolveReceiveResolution(accepted, file),
    );
    await _writeJson(
      request.response,
      HttpStatus.conflict,
      {'ok': false, 'error': 'cancelled'},
    );
  }
}

/// Compares MAC strings without exiting at the first differing character.
bool _constantTimeEquals(String? a, String? b) {
  if (a == null || b == null || a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return diff == 0;
}

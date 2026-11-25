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

    final resolution = await _resolveReceiveResolution(accepted, file);
    final tempFile = File(resolution.tempPath);
    await tempFile.parent.create(recursive: true);
    final nextChunkIndex =
        await _nextChunkIndexForTemp(tempFile, file.fileSize);
    final chunkIndex =
        int.tryParse(request.headers.value('x-zap-chunk-index') ?? '') ?? -1;
    final plainSize =
        int.tryParse(request.headers.value('x-zap-plain-size') ?? '') ?? -1;
    _OfflineNearbyEncryptedPayload payload;
    try {
      payload = await _readEncryptedUpload(request);
    } on _OfflineNearbyUploadRequestException catch (error) {
      await _writeJson(
        request.response,
        error.statusCode,
        {'ok': false, 'error': error.errorCode},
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
        resolution: resolution,
      );
      return;
    }
    final expectedPlainSize =
        (file.fileSize - chunkIndex * OfflineNearbyService._chunkSize)
            .clamp(0, OfflineNearbyService._chunkSize);
    if (chunkIndex != nextChunkIndex ||
        plainSize != expectedPlainSize ||
        (file.fileSize > 0 &&
            chunkIndex * OfflineNearbyService._chunkSize >= file.fileSize)) {
      await _writeJson(
        request.response,
        HttpStatus.conflict,
        {'ok': false, 'error': 'unexpected-chunk'},
      );
      return;
    }

    List<int> plainBytes;
    try {
      plainBytes = await _decryptChunk(
        session,
        transferId,
        chunkIndex,
        file.fileSize,
        plainSize,
        payload,
      );
    } on _OfflineNearbySecurityException catch (error) {
      await _writeJson(
        request.response,
        HttpStatus.forbidden,
        {'ok': false, 'error': error.errorCode},
      );
      return;
    }
    if (plainBytes.length != plainSize) {
      await _writeJson(
        request.response,
        HttpStatus.badRequest,
        {'ok': false, 'error': 'chunk-size-mismatch'},
      );
      return;
    }
    String? deferredDigest;
    if (file.deferredSha256 &&
        (chunkIndex + 1) * OfflineNearbyService._chunkSize >= file.fileSize) {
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
        return;
      }
      deferredDigest = digest;
    }

    // Reuse or open a RandomAccessFile for writing chunks
    RandomAccessFile raf;
    if (_activeReceiveFiles.containsKey(transferId)) {
      raf = _activeReceiveFiles[transferId]!;
    } else {
      raf = await tempFile.open(mode: FileMode.append);
      _activeReceiveFiles[transferId] = raf;
    }
    await raf.writeFrom(plainBytes);

    final writtenBytes = await raf.length();
    _updateTransfer(
      transferId,
      status: chunkIndex > 0 ? 'Resuming…' : 'Receiving…',
      progress: file.fileSize <= 0 ? 0.0 : writtenBytes / file.fileSize,
      transferredBytes: writtenBytes,
      totalBytes: file.fileSize,
    );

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
        deferredDigest == null
            ? resolution
            : _OfflineNearbyReceiveResolution(
                destinationDirectory: resolution.destinationDirectory,
                duplicatePolicy: resolution.duplicatePolicy,
                relativePath: resolution.relativePath,
                tempPath: resolution.tempPath,
                expectedSha256: deferredDigest,
              ),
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

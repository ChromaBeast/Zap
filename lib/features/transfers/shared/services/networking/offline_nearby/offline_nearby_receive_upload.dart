part of 'offline_nearby_service.dart';

extension OfflineNearbyReceiveUpload on OfflineNearbyService {
  Future<void> _handleIncomingUpload(HttpRequest request) async {
    final requestId = request.uri.queryParameters['requestId'] ?? '';
    final transferId = request.uri.queryParameters['transferId'] ?? '';
    final accepted = _acceptedRequests[requestId];
    final file = accepted?.fileForTransfer(transferId);
    final session = await _verifiedSecureSession(request, requestId);
    if (accepted == null || file == null || session == null) {
      await _writeJson(
        request.response,
        HttpStatus.notFound,
        {'ok': false, 'error': 'transfer-not-accepted'},
      );
      return;
    }
    if (session.isTransferCancelled(transferId)) {
      final raf = _activeReceiveFiles.remove(transferId);
      if (raf != null) {
        try {
          await raf.close();
        } catch (_) {}
      }
      final resolution = await _resolveReceiveResolution(accepted, file);
      await _handleNearbyCancelledReceive(
        requestId: requestId,
        transferId: transferId,
        accepted: accepted,
        file: file,
        resolution: resolution,
      );
      await _writeJson(
        request.response,
        HttpStatus.conflict,
        {'ok': false, 'error': 'cancelled'},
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
        resolution: resolution,
      );
      await _writeJson(
        request.response,
        HttpStatus.conflict,
        {'ok': false, 'error': 'cancelled'},
      );
      return;
    }
    if (chunkIndex != nextChunkIndex || plainSize < 0) {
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

    // Reuse or open a RandomAccessFile for writing chunks
    RandomAccessFile raf;
    if (_activeReceiveFiles.containsKey(transferId)) {
      raf = _activeReceiveFiles[transferId]!;
    } else {
      raf = await tempFile.open(mode: FileMode.append);
      _activeReceiveFiles[transferId] = raf;
    }
    await raf.writeFrom(plainBytes);

    final writtenBytes = await tempFile.length();
    _updateTransfer(
      transferId,
      status: chunkIndex > 0 ? 'Resuming...' : 'Receiving...',
      progress: file.fileSize <= 0 ? 0.0 : writtenBytes / file.fileSize,
    );

    try {
      if (session.isTransferCancelled(transferId)) {
        final activeRaf = _activeReceiveFiles.remove(transferId);
        if (activeRaf != null) {
          try {
            await activeRaf.close();
          } catch (_) {}
        }
        await _handleNearbyCancelledReceive(
          requestId: requestId,
          transferId: transferId,
          accepted: accepted,
          file: file,
          resolution: resolution,
        );
        await _writeJson(
          request.response,
          HttpStatus.conflict,
          {'ok': false, 'error': 'cancelled'},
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
        resolution,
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
}


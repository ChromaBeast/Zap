part of 'offline_nearby_service.dart';

extension OfflineNearbySecureUpload on OfflineNearbyService {
  Future<int> _queryResumeChunkIndex(
    OfflineNearbyPeer peer,
    _OfflineNearbySecureSession session,
    String transferId,
  ) async {
    final client = HttpClient();
    try {
      final request = await client.getUrl(
        Uri.http('${peer.address}:${peer.port}', '/nearby/resume', {
          'requestId': session.requestId,
          'transferId': transferId,
        }),
      );
      request.headers.set('x-zap-auth', _sessionToken(session));
      final response = await request.close();
      final body = await utf8.decoder.bind(response).join();
      if (response.statusCode == HttpStatus.conflict &&
          body.contains('cancelled')) {
        throw _OfflineNearbyTransferCancelledException(
          transferId: transferId,
          actor: 'receiver',
          reason: 'user_cancelled',
        );
      }
      if (response.statusCode != HttpStatus.ok || body.isEmpty) return 0;
      final data = jsonDecode(body);
      if (data is! Map) return 0;
      final nextChunkIndex = (data['nextChunkIndex'] as num?)?.toInt() ?? 0;
      return nextChunkIndex < 0 ? 0 : nextChunkIndex;
    } finally {
      client.close(force: true);
    }
  }

  Future<({_OfflineNearbyEncryptedPayload payload, int plainSize, int start})>
      _readAndEncryptChunk(
    RandomAccessFile raf,
    _OfflineNearbySecureSession session,
    _OfflineNearbyOutgoingFile desc,
    int chunkIndex,
    int totalBytes,
  ) async {
    final start = chunkIndex * OfflineNearbyService._chunkSize;
    final end =
        (start + OfflineNearbyService._chunkSize).clamp(0, totalBytes);
    final lengthToRead = end - start;
    await raf.setPosition(start);
    final bytes = await raf.read(lengthToRead);
    if (bytes.length != lengthToRead) {
      throw StateError(
          'Failed to read chunk bytes completely from RandomAccessFile');
    }
    final payload = await _encryptChunk(
      session,
      desc.transferId,
      chunkIndex,
      totalBytes,
      bytes,
    );
    return (payload: payload, plainSize: bytes.length, start: start);
  }

  Future<void> _uploadToPeer(
    OfflineNearbyPeer peer,
    _OfflineNearbySecureSession session,
    _OfflineNearbyOutgoingFile desc,
    int nextChunkIndex,
  ) async {
    final filePath = desc.file.path;
    if (filePath == null || filePath.isEmpty) {
      throw StateError('Nearby transfer requires a local file path');
    }
    final file = File(filePath);
    final totalBytes = desc.file.size;
    final totalChunks = (totalBytes / OfflineNearbyService._chunkSize).ceil();
    if (nextChunkIndex < 0 || nextChunkIndex > totalChunks) {
      throw StateError(
        'Invalid resume chunk index $nextChunkIndex for $totalChunks chunks',
      );
    }
    final raf = await file.open(mode: FileMode.read);
    final client = HttpClient();
    try {
      Future<
              ({
                _OfflineNearbyEncryptedPayload payload,
                int plainSize,
                int start
              })>?
          pendingNext;
      if (nextChunkIndex < totalChunks) {
        pendingNext = _readAndEncryptChunk(
          raf,
          session,
          desc,
          nextChunkIndex,
          totalBytes,
        );
      }

      for (var chunkIndex = nextChunkIndex;
          chunkIndex < totalChunks;
          chunkIndex += 1) {
        if (_isNearbyTransferCancelled(desc.transferId)) {
          throw _OfflineNearbyTransferCancelledException(
            transferId: desc.transferId,
            actor: 'sender',
            reason: 'user_cancelled',
          );
        }

        final current = await pendingNext!;
        if (chunkIndex + 1 < totalChunks) {
          pendingNext = _readAndEncryptChunk(
            raf,
            session,
            desc,
            chunkIndex + 1,
            totalBytes,
          );
        } else {
          pendingNext = null;
        }

        await _uploadChunk(
          peer,
          session,
          desc.transferId,
          chunkIndex,
          totalBytes,
          current.plainSize,
          current.payload,
          client: client,
        );
        final sentBytes =
            (current.start + current.plainSize).clamp(0, totalBytes);
        _updateTransfer(
          desc.transferId,
          status: sentBytes > current.plainSize
              ? 'Resuming nearby transfer…'
              : 'Uploading…',
          progress: totalBytes <= 0 ? 0.0 : sentBytes / totalBytes,
        );
      }
      if (_isNearbyTransferCancelled(desc.transferId)) {
        throw _OfflineNearbyTransferCancelledException(
          transferId: desc.transferId,
          actor: 'sender',
          reason: 'user_cancelled',
        );
      }
      _clearNearbyRecovery([desc.transferId]);
      await _logHistory(
        historyId: desc.transferId,
        transferId: desc.transferId,
        fileName: desc.file.name,
        fileSize: desc.file.size,
        userOrDeviceName: peer.displayName,
        isSender: true,
        status: 'completed',
        filePath: filePath,
        verificationState: desc.sha256 == null
            ? TransferVerificationState.none
            : TransferVerificationState.skipped,
      );
      _updateTransfer(desc.transferId, status: 'Completed', progress: 1.0);
      _scheduleTransferCleanup(desc.transferId);
    } finally {
      await raf.close();
      client.close(force: true);
    }
  }

  Future<void> _uploadChunk(
    OfflineNearbyPeer peer,
    _OfflineNearbySecureSession session,
    String transferId,
    int chunkIndex,
    int fileSize,
    int plainSize,
    _OfflineNearbyEncryptedPayload payload, {
    required HttpClient client,
  }) async {
    try {
      final request = await client.putUrl(
        Uri.http('${peer.address}:${peer.port}', '/nearby/upload', {
          'requestId': session.requestId,
          'transferId': transferId,
        }),
      );
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set('x-zap-auth', _sessionToken(session));
      request.headers.set('x-zap-chunk-index', chunkIndex.toString());
      request.headers.set('x-zap-file-size', fileSize.toString());
      request.headers.set('x-zap-plain-size', plainSize.toString());
      request.write(jsonEncode(payload.toJson()));
      final response = await request.close();
      final body = await utf8.decoder.bind(response).join();
      if (response.statusCode == HttpStatus.conflict &&
          body.contains('cancelled')) {
        throw _OfflineNearbyTransferCancelledException(
          transferId: transferId,
          actor: 'receiver',
          reason: 'user_cancelled',
        );
      }
      if (response.statusCode != HttpStatus.ok) {
        throw StateError(body.isEmpty ? 'Nearby upload failed' : body);
      }
    } finally {
      // client is managed and closed by the caller
    }
  }

}

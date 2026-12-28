part of 'offline_nearby_service.dart';

extension OfflineNearbySecureUpload on OfflineNearbyService {
  /// With [surfaceLastError], a receiver-recorded failure of the previous
  /// stream upload is thrown as a [StateError] instead of being ignored.
  Future<int> _queryResumeChunkIndex(
    OfflineNearbyPeer peer,
    _OfflineNearbySecureSession session,
    String transferId, {
    bool surfaceLastError = false,
  }) async {
    final client = HttpClient();
    try {
      // requestId/transferId in the URL are routing hints only — the real
      // auth is in the headers checked by _verifiedSecureSession.
      final request = await client.getUrl(
        Uri.http('${peer.address}:${peer.port}', '/nearby/resume', {
          'requestId': session.requestId,
          'transferId': transferId,
        }),
      );
      _requestAuthHeaders(
        session,
        method: 'GET',
        path: '/nearby/resume',
        transferId: transferId,
      ).forEach(request.headers.set);
      final response = await request.close();
      final body = await readNearbyReply(response);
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
      final lastError = data['lastError'];
      if (surfaceLastError && lastError is String && lastError.isNotEmpty) {
        throw StateError('Receiver rejected the upload: $lastError');
      }
      final nextChunkIndex = (data['nextChunkIndex'] as num?)?.toInt() ?? 0;
      return nextChunkIndex < 0 ? 0 : nextChunkIndex;
    } finally {
      client.close(force: true);
    }
  }

  Future<
      ({
        _OfflineNearbyEncryptedPayload payload,
        int plainSize,
        int start,
        List<int> plainBytes
      })> _readAndEncryptChunk(
    RandomAccessFile raf,
    _OfflineNearbySecureSession session,
    _OfflineNearbyOutgoingFile desc,
    int chunkIndex,
    int totalBytes,
  ) async {
    final start = chunkIndex * OfflineNearbyService._chunkSize;
    final end = (start + OfflineNearbyService._chunkSize).clamp(0, totalBytes);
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
    return (
      payload: payload,
      plainSize: bytes.length,
      start: start,
      plainBytes: bytes
    );
  }

  Future<void> _uploadToPeer(
      OfflineNearbyPeer peer,
      _OfflineNearbySecureSession session,
      _OfflineNearbyOutgoingFile desc,
      int nextChunkIndex,
      {required bool deferredSha256,
      bool streaming = false}) async {
    final filePath = desc.file.path;
    if (filePath == null || filePath.isEmpty) {
      throw StateError('Nearby transfer requires a local file path');
    }
    final file = File(filePath);
    final totalBytes = desc.file.size;
    final totalChunks =
        math.max(1, (totalBytes / OfflineNearbyService._chunkSize).ceil());
    if (nextChunkIndex < 0 || nextChunkIndex > totalChunks) {
      throw StateError(
        'Invalid resume chunk index $nextChunkIndex for $totalChunks chunks',
      );
    }
    final raf = await file.open(mode: FileMode.read);
    final client = HttpClient();
    final digestSink = _NearbyDigestSink();
    final hashInput = startSha256Conversion(digestSink);
    try {
      if (deferredSha256 && nextChunkIndex > 0) {
        await for (final prefix in file.openRead(
          0,
          nextChunkIndex * OfflineNearbyService._chunkSize,
        )) {
          hashInput.add(prefix);
        }
      }
      if (streaming) {
        if (nextChunkIndex < totalChunks) {
          await _streamFileToPeer(
              peer, session, desc, raf, nextChunkIndex, totalChunks,
              deferredSha256: deferredSha256,
              digestSink: digestSink,
              hashInput: hashInput);
        }
      } else {
        await _uploadChunksPipelined(
          peer,
          session,
          desc,
          raf,
          client,
          nextChunkIndex: nextChunkIndex,
          totalChunks: totalChunks,
          deferredSha256: deferredSha256,
          digestSink: digestSink,
          hashInput: hashInput,
        );
      }
      _throwIfNearbyUploadCancelled(desc.transferId);
      await _completeNearbyUpload(peer, desc, filePath);
    } finally {
      if (digestSink.value == null) hashInput.close();
      try {
        await raf.close();
      } on Object {
        // Keep the upload error; a leaked prefetch may still hold the file.
      }
      client.close(force: true);
    }
  }

  /// Reads and encrypts the next chunk while the current one is uploading.
  Future<void> _uploadChunksPipelined(
    OfflineNearbyPeer peer,
    _OfflineNearbySecureSession session,
    _OfflineNearbyOutgoingFile desc,
    RandomAccessFile raf,
    HttpClient client, {
    required int nextChunkIndex,
    required int totalChunks,
    required bool deferredSha256,
    required _NearbyDigestSink digestSink,
    required ByteConversionSink hashInput,
  }) async {
    final totalBytes = desc.file.size;
    Future<_EncryptedChunk>? pendingNext;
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
      if (deferredSha256) hashInput.add(current.plainBytes);
      final isFinal = chunkIndex + 1 == totalChunks;
      String? finalDigest;
      if (deferredSha256 && isFinal) {
        hashInput.close();
        finalDigest = digestSink.value?.toString();
        desc.sha256 = finalDigest;
      }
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
        finalSha256: finalDigest,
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
        transferredBytes: sentBytes,
        totalBytes: totalBytes,
      );
    }
  }

  void _throwIfNearbyUploadCancelled(String transferId) {
    if (_isNearbyTransferCancelled(transferId)) {
      throw _OfflineNearbyTransferCancelledException(
        transferId: transferId,
        actor: 'sender',
        reason: 'user_cancelled',
      );
    }
  }

  Future<void> _completeNearbyUpload(
    OfflineNearbyPeer peer,
    _OfflineNearbyOutgoingFile desc,
    String filePath,
  ) async {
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
    String? finalSha256,
  }) async {
    try {
      // Same as above: IDs route the request, the headers authorize it.
      final request = await client.putUrl(
        Uri.http('${peer.address}:${peer.port}', '/nearby/upload', {
          'requestId': session.requestId,
          'transferId': transferId,
        }),
      );
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      _requestAuthHeaders(
        session,
        method: 'PUT',
        path: '/nearby/upload',
        transferId: transferId,
        chunkIndex: chunkIndex,
      ).forEach(request.headers.set);
      request.headers.set('x-zap-file-size', fileSize.toString());
      request.headers.set('x-zap-plain-size', plainSize.toString());
      if (finalSha256 != null) {
        request.headers.set('x-zap-sha256', finalSha256);
        request.headers.set(
            'x-zap-sha256-proof',
            base64UrlEncode(
                legacy_crypto.Hmac(legacy_crypto.sha256, session.authKey)
                    .convert(utf8.encode('sha256:$transferId:$finalSha256'))
                    .bytes));
      }
      // dart:io sends chunked bodies unless the length is set, and the
      // receiver rejects requests without a Content-Length.
      final body = utf8.encode(jsonEncode(payload.toJson()));
      request.contentLength = body.length;
      request.add(body);
      final response = await request.close();
      final responseBody = await readNearbyReply(response);
      if (response.statusCode == HttpStatus.conflict &&
          responseBody.contains('cancelled')) {
        throw _OfflineNearbyTransferCancelledException(
          transferId: transferId,
          actor: 'receiver',
          reason: 'user_cancelled',
        );
      }
      if (response.statusCode != HttpStatus.ok) {
        throw StateError(
            responseBody.isEmpty ? 'Nearby upload failed' : responseBody);
      }
    } finally {
      // client is managed and closed by the caller
    }
  }
}

class _NearbyDigestSink implements Sink<legacy_crypto.Digest> {
  legacy_crypto.Digest? value;
  @override
  void add(legacy_crypto.Digest digest) => value = digest;
  @override
  void close() {}
}

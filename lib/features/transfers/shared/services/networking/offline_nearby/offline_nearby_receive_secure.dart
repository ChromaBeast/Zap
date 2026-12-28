part of 'offline_nearby_service.dart';

class _OfflineNearbyUploadRequestException implements Exception {
  const _OfflineNearbyUploadRequestException(this.statusCode, this.errorCode);

  final int statusCode;
  final String errorCode;
}

extension OfflineNearbyReceiveSecure on OfflineNearbyService {
  Future<int> _nextChunkIndexForTemp(
    File tempFile,
    int fileSize,
  ) async {
    if (!await tempFile.exists()) return 0;
    final length = await tempFile.length();
    final aligned = length - (length % OfflineNearbyService._chunkSize);
    if (aligned != length) {
      final raf = await tempFile.open(mode: FileMode.append);
      try {
        await raf.truncate(aligned);
      } finally {
        await raf.close();
      }
    }
    if (aligned >= fileSize) {
      // A complete temp file has not been finalized yet. Re-send its last
      // chunk so the receiver can verify the final digest and commit it. An
      // empty file has one empty chunk, so stale bytes are dropped entirely.
      final lastChunk = fileSize == 0
          ? 0
          : (fileSize / OfflineNearbyService._chunkSize).ceil() - 1;
      final raf = await tempFile.open(mode: FileMode.writeOnlyAppend);
      try {
        await raf.truncate(lastChunk * OfflineNearbyService._chunkSize);
      } finally {
        await raf.close();
      }
      return lastChunk;
    }
    return aligned ~/ OfflineNearbyService._chunkSize;
  }

  Future<_OfflineNearbySecureSession?> _verifiedSecureSession(
    HttpRequest request,
    String requestId,
  ) async {
    final session = _secureSessions[requestId];
    if (session == null) {
      await _writeJson(
        request.response,
        HttpStatus.notFound,
        {'ok': false, 'error': 'secure-session-missing'},
      );
      return null;
    }
    if (!session.verified || !_isAuthorizedRequest(request, session,
            transferId: request.uri.queryParameters['transferId'] ?? '')) {
      await _writeJson(
        request.response,
        HttpStatus.forbidden,
        {'ok': false, 'error': 'verification-required'},
      );
      return null;
    }
    return session;
  }

  Future<void> _handleResumeRequest(HttpRequest request) async {
    final requestId = request.uri.queryParameters['requestId'] ?? '';
    final transferId = request.uri.queryParameters['transferId'] ?? '';
    // A finished cancel drops the request and its session, so a sender whose
    // upload socket was reset still needs the verdict, not a 404. Check this
    // before _verifiedSecureSession, which answers a missing session itself.
    if (!_secureSessions.containsKey(requestId)) {
      await _writeResumeMiss(request, transferId);
      return;
    }
    final session = await _verifiedSecureSession(request, requestId);
    if (session == null) return; // already answered
    final accepted = _acceptedRequests[requestId];
    final file = accepted?.fileForTransfer(transferId);
    if (accepted == null || file == null) {
      await _writeResumeMiss(request, transferId);
      return;
    }
    if (session.isTransferCancelled(transferId)) {
      await _writeJson(request.response, HttpStatus.conflict,
          {'ok': false, 'error': 'cancelled'});
      return;
    }
    final resolution = await _resolveReceiveResolution(accepted, file);
    final nextChunkIndex =
        await _nextChunkIndexForTemp(File(resolution.tempPath), file.fileSize);
    // lastError is informational: older senders ignore it, and a resume still
    // restarts from the last verified chunk.
    final lastError = session.lastStreamErrors[transferId];
    await _writeJson(request.response, HttpStatus.ok, {
      'ok': true,
      'nextChunkIndex': nextChunkIndex,
      if (lastError != null) 'lastError': lastError,
    });
  }

  /// Nothing to resume: a cancelled transfer says so, anything else restarts.
  Future<void> _writeResumeMiss(HttpRequest request, String transferId) {
    final cancelled = _isNearbyTransferCancelled(transferId);
    return _writeJson(
      request.response,
      cancelled ? HttpStatus.conflict : HttpStatus.notFound,
      cancelled
          ? {'ok': false, 'error': 'cancelled'}
          : {'ok': false, 'offset': 0},
    );
  }

  Future<_OfflineNearbyEncryptedPayload> _readEncryptedUpload(
    HttpRequest request,
  ) async {
    final contentLength = request.contentLength;
    if (contentLength <= 0) {
      throw const _OfflineNearbyUploadRequestException(
        HttpStatus.badRequest,
        'missing-content-length',
      );
    }
    if (contentLength > OfflineNearbyService._maxUploadPayloadBytes) {
      throw const _OfflineNearbyUploadRequestException(
        HttpStatus.requestEntityTooLarge,
        'payload-too-large',
      );
    }
    final contentType = request.headers.contentType?.mimeType ?? '';
    if (contentType != ContentType.json.mimeType) {
      throw const _OfflineNearbyUploadRequestException(
        HttpStatus.badRequest,
        'invalid-content-type',
      );
    }
    try {
      final body = await utf8.decoder.bind(request).join();
      final decoded = jsonDecode(body);
      if (decoded is! Map) {
        throw const FormatException('Expected JSON object');
      }
      return _OfflineNearbyEncryptedPayload.fromJson(
        Map<String, dynamic>.from(decoded),
      );
    } on FormatException {
      throw const _OfflineNearbyUploadRequestException(
        HttpStatus.badRequest,
        'invalid-json',
      );
    } on Object {
      throw const _OfflineNearbyUploadRequestException(
        HttpStatus.badRequest,
        'invalid-payload',
      );
    }
  }
}

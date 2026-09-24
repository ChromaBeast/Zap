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
      // chunk so the receiver can verify the final digest and commit it.
      if (fileSize == 0) return 0;
      final lastChunk = (fileSize / OfflineNearbyService._chunkSize).ceil() - 1;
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
    if (!session.verified || !_isAuthorizedRequest(request, session)) {
      await _writeJson(
        request.response,
        HttpStatus.forbidden,
        {'ok': false, 'error': 'verification-required'},
      );
      return null;
    }
    return session;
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

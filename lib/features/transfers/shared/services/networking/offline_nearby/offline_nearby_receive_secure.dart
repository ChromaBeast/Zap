part of 'offline_nearby_service.dart';

extension OfflineNearbyReceiveSecure on OfflineNearbyService {
  Future<int> _nextChunkIndexForTemp(
    File tempFile,
    int fileSize,
  ) async {
    if (!await tempFile.exists()) return 0;
    final length = await tempFile.length();
    final aligned = length - (length % OfflineNearbyService._chunkSize);
    if (aligned != length) {
      final bytes = await tempFile.readAsBytes();
      await tempFile.writeAsBytes(bytes.sublist(0, aligned), flush: true);
    }
    if (aligned >= fileSize) {
      return (fileSize / OfflineNearbyService._chunkSize).ceil();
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
    final body = await utf8.decoder.bind(request).join();
    return _OfflineNearbyEncryptedPayload.fromJson(
      Map<String, dynamic>.from(jsonDecode(body) as Map),
    );
  }
}

part of 'offline_nearby_service.dart';

extension OfflineNearbySecurityClient on OfflineNearbyService {
  Future<bool> _supportsDeferredSha256(OfflineNearbyPeer peer) async {
    final client = HttpClient();
    try {
      final request = await client.getUrl(
        Uri.http('${peer.address}:${peer.port}', '/nearby/capabilities'),
      );
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) return false;
      final body = await utf8.decoder.bind(response).join();
      return (jsonDecode(body) as Map)['deferredSha256'] == true;
    } catch (_) {
      return false;
    } finally {
      client.close(force: true);
    }
  }

  Future<_OfflineNearbyRequestResponse> _sendNearbyRequest(
    OfflineNearbyPeer peer, {
    required String requestId,
    required _OfflineNearbySecureSession session,
    required String senderName,
    required String senderUid,
    required String senderDeviceId,
    required String targetDeviceId,
    String? friendSessionId,
    required List<Map<String, dynamic>> files,
  }) async {
    final client = HttpClient();
    final request = await client.postUrl(
      Uri.http('${peer.address}:${peer.port}', '/nearby/request'),
    );
    final payload = await _encryptJson(
      session,
      {'senderName': senderName, 'senderUid': senderUid, 'files': files},
      context: 'request:$requestId',
    );
    request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
    request.write(jsonEncode({
      'requestId': requestId,
      'senderPublicKey': await _identityPublicKeyB64(),
      if (friendSessionId != null) 'friendSessionId': friendSessionId,
      if (friendSessionId != null) 'senderUid': senderUid,
      if (friendSessionId != null) 'senderDeviceId': senderDeviceId,
      if (friendSessionId != null) 'targetDeviceId': targetDeviceId,
      'payload': payload.toJson(),
    }));
    final response = await request.close();
    final body = await utf8.decoder.bind(response).join();
    client.close(force: true);
    if (response.statusCode != HttpStatus.ok || body.isEmpty) {
      return _OfflineNearbyRequestResponse(
        acceptedIds: const <String>{},
        error: nearbyRefusalCode(response.statusCode, body),
      );
    }
    final data = Map<String, dynamic>.from(jsonDecode(body) as Map);
    return _OfflineNearbyRequestResponse(
      deferredSha256: data['deferredSha256'] == true,
      deferredSha256Proof: data['deferredSha256Proof'] as String?,
      acceptedIds: ((data['acceptedFileIds'] as List?) ?? const [])
          .whereType<String>()
          .toSet(),
    );
  }

  Future<void> _confirmNearbySession(
    OfflineNearbyPeer peer,
    _OfflineNearbySecureSession session,
  ) async {
    final client = HttpClient();
    for (var attempt = 0; attempt < 20; attempt += 1) {
      final request = await client.postUrl(
        Uri.http('${peer.address}:${peer.port}', '/nearby/confirm'),
      );
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.write(jsonEncode({
        'requestId': session.requestId,
        'proof': _confirmProof(session),
      }));
      final response = await request.close();
      final body = await utf8.decoder.bind(response).join();
      if (response.statusCode == HttpStatus.ok) {
        client.close(force: true);
        return;
      }
      if (response.statusCode != HttpStatus.conflict ||
          body != 'receiver-not-ready') {
        client.close(force: true);
        throw StateError(body.isEmpty ? 'Nearby verification failed' : body);
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    client.close(force: true);
    throw StateError('Nearby verification timed out');
  }
}

/// Why a receiver refused a request, or null when its user declined
/// (409 with no error code, which older receivers also send).
String? nearbyRefusalCode(int statusCode, String body) {
  String? error;
  try {
    final data = jsonDecode(body);
    final code = data is Map ? data['error'] : null;
    if (code is String) error = code;
  } on FormatException {
    error = null;
  }
  if (error != null && error.isNotEmpty) return error;
  if (statusCode == HttpStatus.conflict) return null;
  return 'http-$statusCode';
}

part of 'offline_nearby_service.dart';

extension OfflineNearbySecurityClient on OfflineNearbyService {
  Future<_OfflineNearbyRequestResponse> _sendNearbyRequest(
    OfflineNearbyPeer peer, {
    required String requestId,
    required _OfflineNearbySecureSession session,
    required String senderName,
    required String senderUid,
    required String senderDeviceId,
    required String targetDeviceId,
    String? friendSessionId,
    String? codeCommitment,
    required List<Map<String, dynamic>> files,
  }) async {
    final payload = await _encryptJson(
      session,
      {
        'senderName': senderName,
        'senderUid': senderUid,
        if (codeCommitment != null) 'codeCommitment': codeCommitment,
        // Later requests carry a MAC each; the bare token must not suffice.
        'requestMac': true,
        'files': files,
      },
      context: 'request:$requestId',
    );
    final client = HttpClient();
    final int statusCode;
    final String body;
    try {
      final request = await client.postUrl(
        Uri.http('${peer.address}:${peer.port}', '/nearby/request'),
      );
      writeNearbyJson(request, {
        'requestId': requestId,
        'senderPublicKey': await _identityPublicKeyB64(),
        if (friendSessionId != null) 'friendSessionId': friendSessionId,
        if (friendSessionId != null) 'senderUid': senderUid,
        if (friendSessionId != null) 'senderDeviceId': senderDeviceId,
        if (friendSessionId != null) 'targetDeviceId': targetDeviceId,
        'payload': payload.toJson(),
      });
      final response = await request.close();
      statusCode = response.statusCode;
      body = await readNearbyReply(response);
    } finally {
      client.close(force: true);
    }
    if (statusCode != HttpStatus.ok || body.isEmpty) {
      return _OfflineNearbyRequestResponse(
        acceptedIds: const <String>{},
        error: nearbyRefusalCode(statusCode, body),
      );
    }
    final data = Map<String, dynamic>.from(jsonDecode(body) as Map);
    return _OfflineNearbyRequestResponse(
      deferredSha256: data['deferredSha256'] == true,
      deferredSha256Proof: data['deferredSha256Proof'] as String?,
      codeNonce: data['codeNonce'] as String?,
      acceptedIds: ((data['acceptedFileIds'] as List?) ?? const [])
          .whereType<String>()
          .toSet(),
    );
  }

  /// Reveals the nonce committed to in the request, now that the receiver
  /// has fixed its own, and works out the code both screens will show.
  Future<void> _revealPairingNonce(
    OfflineNearbyPeer peer,
    _OfflineNearbySecureSession session,
    String? receiverNonceB64,
  ) async {
    final receiverNonce = OfflineNearbyPairing.decodeNonce(receiverNonceB64);
    final senderNonce = session.senderNonce;
    if (receiverNonce == null || senderNonce == null) {
      throw StateError('The receiver did not take part in code verification');
    }
    final client = HttpClient();
    try {
      final request = await client.postUrl(
        Uri.http('${peer.address}:${peer.port}', '/nearby/reveal'),
      );
      writeNearbyJson(request, {
        'requestId': session.requestId,
        'nonce': OfflineNearbyPairing.encodeNonce(senderNonce),
      });
      final response = await request.close();
      await response.drain<void>();
      if (response.statusCode != HttpStatus.ok) {
        throw StateError('Nearby verification failed');
      }
    } finally {
      client.close(force: true);
    }
    session.verificationCode = OfflineNearbyPairing.verificationCode(
      session.authKey,
      requestId: session.requestId,
      senderNonce: senderNonce,
      receiverNonce: receiverNonce,
    );
  }

  Future<void> _confirmNearbySession(
    OfflineNearbyPeer peer,
    _OfflineNearbySecureSession session,
  ) async {
    final client = HttpClient();
    try {
      for (var attempt = 0; attempt < 20; attempt += 1) {
        final request = await client.postUrl(
          Uri.http('${peer.address}:${peer.port}', '/nearby/confirm'),
        );
        writeNearbyJson(request, {
          'requestId': session.requestId,
          'proof': _confirmProof(session),
        });
        final response = await request.close();
        final body = await readNearbyReply(response);
        if (response.statusCode == HttpStatus.ok) return;
        if (response.statusCode != HttpStatus.conflict ||
            body != 'receiver-not-ready') {
          throw StateError(body.isEmpty ? 'Nearby verification failed' : body);
        }
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
      throw StateError('Nearby verification timed out');
    } finally {
      client.close(force: true);
    }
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

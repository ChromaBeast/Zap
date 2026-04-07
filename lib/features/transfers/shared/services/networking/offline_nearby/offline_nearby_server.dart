part of 'offline_nearby_service.dart';

extension OfflineNearbyServer on OfflineNearbyService {
  Future<void> _ensureServer() async {
    if (_server != null) return;
    final server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
    try {
      server.listen(_handleServerRequest);
      _server = server;
      _serverInitialized = true;
    } catch (_) {
      await server.close(force: true);
      rethrow;
    }
  }

  Future<void> _closeServerIfIdle({required bool force}) async {
    if (!force && (isDiscoverable.value || _shouldAdvertiseOwnDevices)) return;
    if (!_serverInitialized && _server == null) return;
    _serverInitialized = false;
    await _server?.close(force: true);
    _server = null;
  }

  Future<void> _handleServerRequest(HttpRequest request) async {
    final path = request.uri.path;
    if (request.method == 'POST' && path == '/nearby/request') {
      await _handleIncomingRequest(request);
      return;
    }
    if (request.method == 'POST' && path == '/nearby/confirm') {
      await _handleConfirmRequest(request);
      return;
    }
    if (request.method == 'POST' && path == '/nearby/cancel') {
      await _handleCancelRequest(request);
      return;
    }
    if (request.method == 'GET' && path == '/nearby/resume') {
      await _handleResumeRequest(request);
      return;
    }
    if (request.method == 'PUT' && path == '/nearby/upload') {
      await _handleIncomingUpload(request);
      return;
    }
    await _writeJson(
      request.response,
      HttpStatus.notFound,
      {'ok': false, 'error': 'not-found'},
    );
  }

  Future<void> _handleIncomingRequest(HttpRequest request) async {
    Map<String, dynamic> data;
    try {
      final body = await utf8.decoder.bind(request).join();
      final decoded = jsonDecode(body);
      if (decoded is! Map) {
        throw const FormatException('Expected JSON object');
      }
      data = Map<String, dynamic>.from(decoded);
    } catch (_) {
      await _writeJson(
        request.response,
        HttpStatus.badRequest,
        {'accepted': false, 'error': 'invalid-json'},
      );
      return;
    }
    final requestId = data['requestId'] as String? ?? '';
    final senderPublicKey = data['senderPublicKey'] as String? ?? '';
    final session = await _createSecureSession(requestId, senderPublicKey);
    final payload = _OfflineNearbyEncryptedPayload.fromJson(
      Map<String, dynamic>.from((data['payload'] as Map?) ?? const {}),
    );
    final decrypted = await _decryptJson(
      session,
      payload,
      context: 'request:$requestId',
    );
    final senderName = decrypted['senderName'] as String? ?? 'Nearby device';
    final senderUid = decrypted['senderUid'] as String?;
    final files = ((decrypted['files'] as List?) ?? const [])
        .whereType<Map>()
        .map((item) => _OfflineNearbyRequestFile.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList(growable: false);
    final accepted = await _promptIncomingRequest(
      requestId,
      senderName,
      files,
      senderUid: senderUid,
      secureSession: session,
    );
    if (accepted == null ||
        accepted.files.isEmpty ||
        accepted.files.values.every(
          (file) => session.isTransferCancelled(file.transferId),
        )) {
      await _writeJson(
        request.response,
        HttpStatus.conflict,
        {'accepted': false, 'acceptedFileIds': const <String>[]},
      );
      return;
    }
    _acceptedRequests[requestId] = accepted;
    _secureSessions[requestId] = session;
    await _writeJson(
      request.response,
      HttpStatus.ok,
      {
        'accepted': true,
        'acceptedFileIds': accepted.files.keys.toList(growable: false),
      },
    );
    unawaited(_showReceiverVerification(senderName, session));
  }

  Future<void> _handleConfirmRequest(HttpRequest request) async {
    Map<String, dynamic> data;
    try {
      final body = await utf8.decoder.bind(request).join();
      final decoded = jsonDecode(body);
      if (decoded is! Map) {
        throw const FormatException('Expected JSON object');
      }
      data = Map<String, dynamic>.from(decoded);
    } catch (_) {
      request.response.statusCode = HttpStatus.badRequest;
      request.response.write('invalid-json');
      await request.response.close();
      return;
    }
    final requestId = data['requestId'] as String? ?? '';
    final proof = data['proof'] as String? ?? '';
    final session = _secureSessions[requestId];
    if (session == null) {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
      return;
    }
    if (!session.receiverReady) {
      request.response.statusCode = HttpStatus.conflict;
      request.response.write('receiver-not-ready');
      await request.response.close();
      return;
    }
    if (proof != _confirmProof(session)) {
      request.response.statusCode = HttpStatus.forbidden;
      request.response.write('verification-failed');
      await request.response.close();
      return;
    }
    session.verified = true;
    request.response.statusCode = HttpStatus.ok;
    await request.response.close();
  }

  Future<void> _handleResumeRequest(HttpRequest request) async {
    final requestId = request.uri.queryParameters['requestId'] ?? '';
    final transferId = request.uri.queryParameters['transferId'] ?? '';
    final accepted = _acceptedRequests[requestId];
    final file = accepted?.fileForTransfer(transferId);
    final session = await _verifiedSecureSession(request, requestId);
    if (accepted == null || file == null || session == null) {
      await _writeJson(
        request.response,
        HttpStatus.notFound,
        {'ok': false, 'offset': 0},
      );
      return;
    }
    if (session.isTransferCancelled(transferId)) {
      await _writeJson(
        request.response,
        HttpStatus.conflict,
        {'ok': false, 'error': 'cancelled'},
      );
      return;
    }
    final resolution = await _resolveReceiveResolution(accepted, file);
    final tempFile = File(resolution.tempPath);
    final nextChunkIndex =
        await _nextChunkIndexForTemp(tempFile, file.fileSize);
    await _writeJson(
      request.response,
      HttpStatus.ok,
      {'ok': true, 'nextChunkIndex': nextChunkIndex},
    );
  }

  Future<void> _handleCancelRequest(HttpRequest request) async {
    Map<String, dynamic> data;
    try {
      final body = await utf8.decoder.bind(request).join();
      final decoded = jsonDecode(body);
      if (decoded is! Map) {
        throw const FormatException('Expected JSON object');
      }
      data = Map<String, dynamic>.from(decoded);
    } catch (_) {
      await _writeJson(
        request.response,
        HttpStatus.badRequest,
        {'ok': false, 'error': 'invalid-json'},
      );
      return;
    }

    final requestId = data['requestId'] as String? ?? '';
    final transferId = data['transferId'] as String? ?? '';
    final actor = data['actor'] as String? ?? 'unknown';
    final reason = data['reason'] as String? ?? 'user_cancelled';
    final session = _secureSessions[requestId];
    if (session == null || transferId.isEmpty) {
      await _writeJson(
        request.response,
        HttpStatus.ok,
        {'ok': true, 'cancelled': false},
      );
      return;
    }

    session.markTransferCancelled(
      transferId,
      actor: actor,
      reason: reason,
    );
    final accepted = _acceptedRequests[requestId];
    final file = accepted?.fileForTransfer(transferId);
    if (accepted != null && file != null) {
      final resolution = await _resolveReceiveResolution(accepted, file);
      await _handleNearbyCancelledReceive(
        requestId: requestId,
        transferId: transferId,
        accepted: accepted,
        file: file,
        resolution: resolution,
      );
    }
    await _writeJson(
      request.response,
      HttpStatus.ok,
      {'ok': true, 'cancelled': true},
    );
  }

  Future<void> _writeJson(
    HttpResponse response,
    int statusCode,
    Map<String, dynamic> data,
  ) async {
    response.statusCode = statusCode;
    response.headers.contentType = ContentType.json;
    response.write(jsonEncode(data));
    await response.close();
  }
}

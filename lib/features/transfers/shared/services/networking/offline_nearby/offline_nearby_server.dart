part of 'offline_nearby_service.dart';

extension OfflineNearbyServer on OfflineNearbyService {
  Future<void> _ensureServer() async {
    if (_server != null) return;
    if (_serverInitFuture != null) {
      return _serverInitFuture;
    }
    final completer = Completer<void>();
    _serverInitFuture = completer.future;
    try {
      if (_server != null) {
        completer.complete();
        return;
      }
      final server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
      try {
        server.listen(_handleServerRequest);
        _server = server;
        _serverInitialized = true;
      } catch (_) {
        await server.close(force: true);
        rethrow;
      }
      completer.complete();
    } catch (e, st) {
      completer.completeError(e, st);
      rethrow;
    } finally {
      _serverInitFuture = null;
    }
  }

  Future<void> _closeServerIfIdle({required bool force}) async {
    if (!force && (isDiscoverable.value || _shouldAdvertiseOwnDevices)) return;
    if (!_serverInitialized && _server == null) return;
    _serverInitialized = false;
    _serverInitFuture = null;
    final s = _server;
    _server = null;
    await s?.close(force: true);
  }

  Future<void> _handleServerRequest(HttpRequest request) async {
    final path = request.uri.path;
    _debugCountRoute(path);
    if (request.method == 'GET' && path == '/nearby/capabilities') {
      await _writeJson(request.response, HttpStatus.ok, _capabilitiesJson());
    } else if (request.method == 'POST' && path == '/nearby/request') {
      await _handleIncomingRequest(request);
    } else if (request.method == 'POST' && path == '/nearby/reveal') {
      await _handleRevealRequest(request);
    } else if (request.method == 'POST' && path == '/nearby/confirm') {
      await _handleConfirmRequest(request);
    } else if (request.method == 'POST' && path == '/nearby/cancel') {
      await _handleCancelRequest(request);
    } else if (request.method == 'GET' && path == '/nearby/resume') {
      await _handleResumeRequest(request);
    } else if (request.method == 'PUT' && path == '/nearby/upload') {
      await _handleIncomingUpload(request);
    } else if (request.method == 'PUT' && path == '/nearby/upload-stream') {
      await _handleIncomingUploadStream(request);
    } else {
      await _writeJson(request.response, HttpStatus.notFound,
          {'ok': false, 'error': 'not-found'});
    }
  }

  Future<_FriendLanAuthorization?> _authorizeFriendSession(
    Map<String, dynamic> data,
  ) async {
    final friendSessionId = data['friendSessionId'] as String?;
    final authorization = friendSessionId == null
        ? null
        : await _loadFriendLanAuthorization(
            senderUid: data['senderUid'] as String? ?? '',
            senderDeviceId: data['senderDeviceId'] as String? ?? '',
            targetDeviceId: data['targetDeviceId'] as String? ?? '',
            sessionId: friendSessionId,
          );
    if (friendSessionId != null && authorization == null) {
      throw const _OfflineNearbyRequestRefused('friend-session-invalid');
    }
    return authorization;
  }

  Future<Map<String, dynamic>> _decryptIncomingRequest(
    Map<String, dynamic> data,
    _OfflineNearbySecureSession session, {
    required String requestId,
    required String claimedSenderUid,
    required bool authorized,
  }) async {
    final payload = _OfflineNearbyEncryptedPayload.fromJson(
      Map<String, dynamic>.from((data['payload'] as Map?) ?? const {}),
    );
    final decrypted = await _decryptJson(
      session,
      payload,
      context: 'request:$requestId',
    );
    final senderUid = decrypted['senderUid'] as String?;
    if (authorized && senderUid != claimedSenderUid) {
      throw const _OfflineNearbyRequestRefused('sender-mismatch');
    }
    if (!session.friendAuthenticated) {
      // Without a commitment the code could be ground; see the reveal.
      final commitment = decrypted['codeCommitment'];
      if (commitment is! String || commitment.isEmpty) {
        throw const _OfflineNearbyRequestRefused('code-commitment-required');
      }
      session.senderCommitment = commitment;
    }
    session.requiresRequestMac = decrypted['requestMac'] == true;
    await _markRequestHandled(requestId, friend: authorized);
    return decrypted;
  }

  List<_OfflineNearbyRequestFile> _requestedFiles(
    Map<String, dynamic> decrypted,
    _OfflineNearbySecureSession session,
  ) {
    final files = ((decrypted['files'] as List?) ?? const [])
        .whereType<Map>()
        .map((item) => _OfflineNearbyRequestFile.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList(growable: false);
    if (!areNearbyOfferFilesValid(
        files.map((file) => (id: file.transferId, size: file.fileSize)))) {
      throw const _OfflineNearbyRequestRefused('invalid-files');
    }
    final authorization = session.friendAuthorization;
    if (authorization?.friendRequestId != null) {
      final acceptedIds =
          authorization?.acceptedTransferIds ?? const <String>{};
      if (files.any((file) => !acceptedIds.contains(file.transferId))) {
        throw const _OfflineNearbyRequestRefused('file-not-accepted');
      }
    }
    return files;
  }

  /// Asks the user, then answers the sender with the accepted file ids.
  Future<void> _answerIncomingRequest(
    HttpRequest request,
    _OfflineNearbySecureSession session, {
    required String requestId,
    required String senderName,
    required String? senderUid,
    required List<_OfflineNearbyRequestFile> files,
  }) async {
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
    if (!session.friendAuthenticated) {
      session.receiverNonce = OfflineNearbyPairing.newNonce();
    }
    await _writeJson(
      request.response,
      HttpStatus.ok,
      {
        'accepted': true,
        'deferredSha256': true,
        'deferredSha256Proof': _confirmProof(session),
        'acceptedFileIds': accepted.files.keys.toList(growable: false),
        if (session.receiverNonce != null)
          'codeNonce': OfflineNearbyPairing.encodeNonce(session.receiverNonce!),
      },
    );
    // A code-verified session shows its code once the sender reveals.
    session.senderLabel = senderName;
    if (session.friendAuthenticated) session.receiverReady = true;
  }

  Future<void> _handleIncomingRequest(HttpRequest request) async {
    final source = request.connectionInfo?.remoteAddress.address ?? '';
    if (!_requestLimiter.tryAcquire(source)) {
      await _writeJson(request.response, HttpStatus.tooManyRequests,
          {'accepted': false, 'error': 'busy'});
      return;
    }
    try {
      final data = await _readJsonRequest(
        request,
        maxContentLength: OfflineNearbyService._maxRequestPayloadBytes,
      );
      final requestId = data['requestId'] as String? ?? '';
      final claimedSenderUid = data['senderUid'] as String? ?? '';
      _refuseRepeatedRequest(requestId,
          friend: data['friendSessionId'] != null);
      final authorization = await _authorizeFriendSession(data);
      final session = await _createSecureSession(
        requestId,
        data['senderPublicKey'] as String? ?? '',
        friendSecret: authorization?.secret,
        friendAuthorization: authorization,
      );
      final decrypted = await _decryptIncomingRequest(
        data,
        session,
        requestId: requestId,
        claimedSenderUid: claimedSenderUid,
        authorized: authorization != null,
      );
      final senderUid = decrypted['senderUid'] as String?;
      final senderName = sanitizeSenderLabel(
        decrypted['senderName'] as String?,
        senderId: senderUid ?? requestId,
        fallback: 'Nearby device',
      );
      final files = _requestedFiles(decrypted, session);
      if (files.any((file) => file.deferredSha256 && file.sha256 != null)) {
        await _writeJson(request.response, HttpStatus.badRequest,
            {'accepted': false, 'error': 'invalid-integrity-mode'});
        return;
      }
      session.offerApproved = await _takeFriendApproval(session, files);
      await _answerIncomingRequest(
        request,
        session,
        requestId: requestId,
        senderName: senderName,
        senderUid: senderUid,
        files: files,
      );
    } on OfflineNearbyJsonRequestException catch (error) {
      await _writeJson(
        request.response,
        error.statusCode,
        {'accepted': false, 'error': error.errorCode},
      );
    } on _OfflineNearbySecurityException catch (error) {
      Zap.log(
          'OfflineNearby: request security check failed (${error.errorCode})');
      await _writeJson(
        request.response,
        HttpStatus.badRequest,
        {'accepted': false, 'error': error.errorCode},
      );
    } on _OfflineNearbyRequestRefused catch (refusal) {
      Zap.log('OfflineNearby: refused incoming request (${refusal.errorCode})');
      await _writeJson(request.response, HttpStatus.forbidden,
          {'accepted': false, 'error': refusal.errorCode});
    } on Object catch (error) {
      // Type only: messages can carry file paths or peer addresses.
      Zap.log('OfflineNearby: incoming request failed (${error.runtimeType})');
      await _writeJson(request.response, HttpStatus.badRequest,
          {'accepted': false, 'error': 'invalid-request'});
    } finally {
      _requestLimiter.release(source);
    }
  }

  Future<void> _handleCancelRequest(HttpRequest request) async {
    try {
      final data = await _readJsonRequest(
        request,
        maxContentLength: OfflineNearbyService._maxCancelPayloadBytes,
      );
      final requestId = data['requestId'] as String? ?? '';
      final transferId = data['transferId'] as String? ?? '';
      final actor = data['actor'] as String? ?? 'unknown';
      final reason = data['reason'] as String? ?? 'user_cancelled';
      final session = _secureSessions[requestId];
      // Unknown id, empty transfer and bad token all look the same, so this
      // endpoint cannot be used to probe which request ids exist.
      if (session == null ||
          transferId.isEmpty ||
          !_isAuthorizedRequest(request, session,
              transferId: transferId, detail: '$actor|$reason')) {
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
    } on OfflineNearbyJsonRequestException catch (error) {
      await _writeJson(
        request.response,
        error.statusCode,
        {'ok': false, 'error': error.errorCode},
      );
    } on Object {
      await _writeJson(
        request.response,
        HttpStatus.badRequest,
        {'ok': false, 'error': 'invalid-request'},
      );
    }
  }

  Future<void> _writeJson(
      HttpResponse response, int statusCode, Map<String, dynamic> data) async {
    response.statusCode = statusCode;
    response.headers.contentType = ContentType.json;
    response.write(jsonEncode(data));
    await response.close();
  }
}

extension OfflineNearbyHttpRequest on OfflineNearbyService {
  Future<Map<String, dynamic>> _readJsonRequest(
    HttpRequest request, {
    required int maxContentLength,
  }) async {
    OfflineNearbyRequestPayload.validateHeaders(
      contentLength: request.contentLength,
      contentType: request.headers.contentType?.mimeType ?? '',
      maxContentLength: maxContentLength,
    );
    try {
      final body = await utf8.decoder
          .bind(request)
          .join()
          .timeout(const Duration(seconds: 5));
      return OfflineNearbyRequestPayload.decodeBody(body);
    } on TimeoutException {
      throw const OfflineNearbyJsonRequestException(
        HttpStatus.requestTimeout,
        'request-timeout',
      );
    } on OfflineNearbyJsonRequestException {
      rethrow;
    } on Object {
      throw const OfflineNearbyJsonRequestException(
        HttpStatus.badRequest,
        'invalid-payload',
      );
    }
  }
}

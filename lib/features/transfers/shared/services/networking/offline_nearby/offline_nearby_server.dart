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

  Future<void> _handleIncomingRequest(HttpRequest request) async {
    try {
      final data = await _readJsonRequest(
        request,
        maxContentLength: OfflineNearbyService._maxRequestPayloadBytes,
      );
      final requestId = data['requestId'] as String? ?? '';
      final senderPublicKey = data['senderPublicKey'] as String? ?? '';
      final friendSessionId = data['friendSessionId'] as String?;
      final claimedSenderUid = data['senderUid'] as String? ?? '';
      final authorization = friendSessionId == null
          ? null
          : await _loadFriendLanAuthorization(
              senderUid: claimedSenderUid,
              senderDeviceId: data['senderDeviceId'] as String? ?? '',
              targetDeviceId: data['targetDeviceId'] as String? ?? '',
              sessionId: friendSessionId,
            );
      if (friendSessionId != null && authorization == null) {
        throw const _OfflineNearbyRequestRefused('friend-session-invalid');
      }
      final session = await _createSecureSession(
        requestId,
        senderPublicKey,
        friendSecret: authorization?.secret,
        friendPreaccepted: authorization?.preaccepted ?? false,
        friendAcceptedTransferIds: authorization?.acceptedTransferIds,
      );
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
      if (authorization != null && senderUid != claimedSenderUid) {
        throw const _OfflineNearbyRequestRefused('sender-mismatch');
      }
      final files = ((decrypted['files'] as List?) ?? const [])
          .whereType<Map>()
          .map((item) => _OfflineNearbyRequestFile.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(growable: false);
      if (session.friendPreaccepted &&
          (session.friendAcceptedTransferIds == null ||
              files.isEmpty ||
              files.any((file) => !session.friendAcceptedTransferIds!
                  .contains(file.transferId)))) {
        throw const _OfflineNearbyRequestRefused('file-not-accepted');
      }
      if (files.any((file) => file.deferredSha256 && file.sha256 != null)) {
        await _writeJson(request.response, HttpStatus.badRequest,
            {'accepted': false, 'error': 'invalid-integrity-mode'});
        return;
      }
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
          'deferredSha256': true,
          'deferredSha256Proof': _confirmProof(session),
          'acceptedFileIds': accepted.files.keys.toList(growable: false),
        },
      );
      if (session.friendAuthenticated) {
        session.receiverReady = true;
      } else {
        unawaited(_showReceiverVerification(senderName, session));
      }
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
    }
  }

  Future<void> _handleResumeRequest(HttpRequest request) async {
    final requestId = request.uri.queryParameters['requestId'] ?? '';
    final transferId = request.uri.queryParameters['transferId'] ?? '';
    final accepted = _acceptedRequests[requestId];
    final file = accepted?.fileForTransfer(transferId);
    final session = await _verifiedSecureSession(request, requestId);
    if (accepted == null || file == null || session == null) {
      // A finished cancel drops the request and its session, so a sender whose
      // upload socket was reset still needs the verdict, not a 404.
      final cancelled = _isNearbyTransferCancelled(transferId);
      await _writeJson(
        request.response,
        cancelled ? HttpStatus.conflict : HttpStatus.notFound,
        cancelled
            ? {'ok': false, 'error': 'cancelled'}
            : {'ok': false, 'offset': 0},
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
      if (session == null || transferId.isEmpty) {
        await _writeJson(
          request.response,
          HttpStatus.ok,
          {'ok': true, 'cancelled': false},
        );
        return;
      }
      if (!_isAuthorizedRequest(request, session)) {
        await _writeJson(
          request.response,
          HttpStatus.forbidden,
          {'ok': false, 'error': 'verification-required'},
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

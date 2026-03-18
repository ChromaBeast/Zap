part of 'remote_share_controller.dart';

mixin _RemoteShareFriendSendMixin on _RemoteShareStateMixin, _RemoteSharePreflightMixin, _RemoteShareNudgeMixin {
  Future<void> initiateTransferByEmail(
      PlatformFile file, String email) async {
    try {
      Get.dialog(const Center(child: CircularProgressIndicator()),
          barrierDismissible: false);
      final user = await _requestService.searchUserByEmail(email);
      Get.back();
      if (user == null) {
        AppToast.error('User with email $email not found');
        return;
      }
      await initiateUserTransfer(file, user['uid']!);
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      AppToast.error('Failed to resolve user', detail: e.toString());
    }
  }

  Future<void> initiateUserTransfer(
      PlatformFile file, String targetUid) async {
    if (!await _preflightFriendTransfer(file, targetUid)) return;

    final transferId = DateTime.now().millisecondsSinceEpoch.toString();
    _currentTransferId = transferId;
    _addTransfer({
      'id': transferId,
      'fileName': file.name,
      'status': 'Preparing...',
      'progress': 0.0,
      'isDownload': false,
    });
    _telemetry.start(transferId, type: 'remote_friend_send', context: {
      'targetUid': targetUid,
      'fileName': file.name,
      'fileSize': file.size,
    });

    final rateWait = _requestService.rateLimitRemaining(targetUid);
    if (rateWait != null) {
      _applyRateLimitToTransfer(transferId, targetUid,
          retryAfter: rateWait, serverTriggered: false);
      return;
    }

    try {
      _updateTransfer(transferId, status: 'Notifying friend...');
      await _sendFriendNudge(targetUid, file.name);
      _telemetry.event(transferId, 'friend_nudged', data: {
        'targetUid': targetUid,
      });
      _updateTransfer(transferId, status: 'Creating request...');
      final requestId = await _requestService.sendRequest(
          recipientUid: targetUid,
          fileName: file.name,
          fileSize: file.size);
      _requestService.recordRequestSent(targetUid);
      _telemetry.event(transferId, 'request_sent',
          data: {'requestId': requestId});

      Get.dialog(const Center(child: CircularProgressIndicator()),
          barrierDismissible: false);

      StreamSubscription<DatabaseEvent>? streamSub;
      Timer? fallbackTimer;
      void cancelListeners() {
        streamSub?.cancel();
        fallbackTimer?.cancel();
      }

      streamSub =
          _requestService.watchRequest(targetUid, requestId).listen((event) {
        final data = event.snapshot.value as Map?;
        if (data == null) return;
        final status = data['status'];
        _telemetry.event(transferId, 'request_status_changed', data: {
          'requestId': requestId,
          'status': status,
          'acceptedDeviceId': data['acceptedDeviceId'],
        });
        if (status == 'accepted') {
          cancelListeners();
          Get.back();
          _requestService.deleteRequest(requestId, recipientUid: targetUid);
          _startTransferToUserDevice(file, targetUid, data['acceptedDeviceId'],
              transferId: transferId);
        } else if (status == 'rejected') {
          cancelListeners();
          _requestService.deleteRequest(requestId, recipientUid: targetUid);
          Get.back();
          _updateTransfer(transferId, status: 'Rejected');
          _scheduleTransferCleanup(transferId);
          AppToast.info('Transfer rejected by recipient');
          _telemetry.end(transferId, 'rejected');
        }
      });

      fallbackTimer = Timer(const Duration(seconds: 60), () {
        streamSub?.cancel();
        if (Get.isDialogOpen ?? false) Get.back();
        _updateTransfer(transferId, status: 'No response');
        _scheduleTransferCleanup(transferId);
        AppToast.info('No response from recipient');
        _telemetry.end(transferId, 'timeout');
      });
    } on FirebaseFunctionsException catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      if (e.code == 'resource-exhausted') {
        _applyRateLimitToTransfer(transferId, targetUid,
            serverTriggered: true);
        return;
      }
      _updateTransfer(transferId,
          status: 'Failed (request)', detail: e.message ?? e.code);
      _scheduleTransferCleanup(transferId);
      AppToast.error('Failed to send request',
          detail: e.message ?? e.toString());
      _telemetry.end(transferId, 'failed',
          data: {'code': e.code, 'message': e.message});
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      _updateTransfer(transferId,
          status: 'Failed (request)', detail: e.toString());
      _scheduleTransferCleanup(transferId);
      AppToast.error('Failed to send request', detail: e.toString());
      _telemetry.end(transferId, 'failed', data: {'error': e.toString()});
    }
  }

  Future<void> _startTransferToUserDevice(
      PlatformFile file, String targetUid, String targetDeviceId,
      {String? transferId}) async {
    final myDeviceId = _deviceService.currentDeviceId;
    if (myDeviceId == null) {
      final effectiveId = transferId ?? _currentTransferId;
      if (effectiveId != null) {
        _updateTransfer(effectiveId,
            status: 'Failed (prepare)', detail: 'Device not ready');
        _scheduleTransferCleanup(effectiveId);
      }
      if (transferId != null) _telemetry.end(transferId, 'no-device-id');
      return;
    }
    final sessionId = await _sessionService.createSession(
        recipientUid: targetUid,
        recipientDeviceId: targetDeviceId,
        senderDeviceId: myDeviceId);
    if (transferId != null) {
      _telemetry.event(transferId, 'session_created', data: {
        'sessionId': sessionId,
        'targetUid': targetUid,
        'targetDeviceId': targetDeviceId,
        'senderDeviceId': myDeviceId,
      });
    }
    await _webRTCManager.startConnection(
      targetDeviceId,
      targetUserId: targetUid,
      transferSessionId: sessionId,
    );

    final effectiveTransferId =
        transferId ?? DateTime.now().millisecondsSinceEpoch.toString();
    _currentTransferId = effectiveTransferId;
    final existingIdx = _activeRemoteTransfers
        .indexWhere((t) => t['id'] == effectiveTransferId);
    if (existingIdx == -1) {
      _addTransfer({
        'id': effectiveTransferId,
        'fileName': file.name,
        'status': 'Connecting...',
        'progress': 0.0,
        'isDownload': false,
      });
    } else {
      _updateTransfer(effectiveTransferId, status: 'Connecting...');
    }
    _telemetry.event(effectiveTransferId, 'webrtc_wait_started', data: {
      'sessionId': sessionId,
      'targetUid': targetUid,
      'targetDeviceId': targetDeviceId,
      'forceRelay': false,
    });
    try {
      await _webRTCManager.waitUntilConnected(timeoutSeconds: 45);
    } on TimeoutException {
      _telemetry.event(effectiveTransferId, 'webrtc_wait_timeout', data: {
        'sessionId': sessionId,
        'forceRelay': false,
      });
      _updateTransfer(effectiveTransferId,
          status: 'Retrying (relay)...',
          detail: 'Attempting TURN fallback.');
      await _webRTCManager.startConnection(
        targetDeviceId,
        targetUserId: targetUid,
        transferSessionId: sessionId,
        forceRelay: true,
      );
      _telemetry.event(effectiveTransferId, 'webrtc_wait_started', data: {
        'sessionId': sessionId,
        'targetUid': targetUid,
        'targetDeviceId': targetDeviceId,
        'forceRelay': true,
      });
      try {
        await _webRTCManager.waitUntilConnected(timeoutSeconds: 45);
      } on TimeoutException {
        _updateTransfer(effectiveTransferId,
            status: 'Failed (connect)',
            detail: 'Connection timed out. Please retry.');
        _scheduleTransferCleanup(effectiveTransferId);
        AppToast.error('Connection timed out',
            detail: 'Check your network and try again.');
        _telemetry.event(effectiveTransferId, 'webrtc_wait_timeout', data: {
          'sessionId': sessionId,
          'forceRelay': true,
        });
        _telemetry.end(effectiveTransferId, 'timeout');
        return;
      }
    }
    try {
      _updateTransfer(effectiveTransferId, status: 'Sending...');
      _telemetry.event(effectiveTransferId, 'webrtc_connected');
      _telemetry.event(effectiveTransferId, 'send_started', data: {
        'fileName': file.name,
        'fileSize': file.size,
      });
      await _webRTCManager.sendData(
        transferId: effectiveTransferId,
        name: file.name,
        size: file.size,
        createStream: (offset) => kIsWeb
            ? file.readStream ?? Stream.value(file.bytes!.toList())
            : File(file.path!).openRead(offset),
      );
      _telemetry.end(effectiveTransferId, 'completed');
    } catch (e) {
      _updateTransfer(effectiveTransferId,
          status: 'Failed (send)', detail: e.toString());
      _scheduleTransferCleanup(effectiveTransferId);
      Get.log('User transfer failed: $e');
      _telemetry.end(effectiveTransferId, 'failed',
          data: {'error': e.toString()});
    }
  }
}

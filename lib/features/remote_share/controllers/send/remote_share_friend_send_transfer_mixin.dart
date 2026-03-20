part of '../remote_share_controller.dart';

mixin _RemoteShareFriendSendTransferMixin
    on
        _RemoteShareStateMixin,
        _RemoteSharePreflightMixin,
        _RemoteShareNudgeMixin {
  @override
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

    final effectiveTransferId =
        transferId ?? DateTime.now().millisecondsSinceEpoch.toString();
    _currentTransferId = effectiveTransferId;
    final existingIdx = _activeRemoteTransfers
        .indexWhere((t) => t.id == effectiveTransferId);
    if (existingIdx == -1) {
      _addTransfer(ActiveTransfer(
        id: effectiveTransferId,
        fileName: file.name,
        status: 'Connecting...',
        progress: 0.0,
        isDownload: false,
      ));
    } else {
      _updateTransfer(effectiveTransferId, status: 'Connecting...');
    }

    final targetDevice =
        await _deviceService.fetchDeviceForUser(targetUid, targetDeviceId);
    final allowPrivateHostCandidates =
        _deviceService.isLikelySameLocalNetwork(targetDevice);
    final attempts = WebRTCConnectionStrategy.attemptsFor(
      allowPrivateHostCandidates
          ? WebRTCTransportPreference.preferDirect
          : WebRTCTransportPreference.preferRelay,
    );
    var connected = false;
    for (var i = 0; i < attempts.length; i += 1) {
      final attempt = attempts[i];
      if (i == 0) {
        _updateTransfer(effectiveTransferId, status: attempt.waitingStatus);
      } else {
        _telemetry.event(effectiveTransferId, 'webrtc_wait_timeout', data: {
          'sessionId': sessionId,
          'forceRelay': attempts[i - 1].forceRelay,
        });
        _updateTransfer(
          effectiveTransferId,
          status: attempts[i - 1].retryStatus,
          detail: attempts[i - 1].retryDetail,
        );
      }

      await _webRTCManager.waitForConnectionSlot(
        transferSessionId: sessionId,
        timeoutSeconds: 90,
      );
      await _webRTCManager.startConnection(
        targetDeviceId,
        targetUserId: targetUid,
        transferSessionId: sessionId,
        forceRelay: attempt.forceRelay,
        allowPrivateHostCandidates: allowPrivateHostCandidates,
      );
      _telemetry.event(effectiveTransferId, 'webrtc_wait_started', data: {
        'sessionId': sessionId,
        'targetUid': targetUid,
        'targetDeviceId': targetDeviceId,
        'forceRelay': attempt.forceRelay,
      });

      try {
        await _webRTCManager.waitUntilConnected(
          timeoutSeconds: 45,
          transferSessionId: sessionId,
        );
        connected = true;
        break;
      } on TimeoutException {
        if (i == attempts.length - 1) {
          _updateTransfer(effectiveTransferId,
              status: 'Failed (connect)',
              detail: 'Connection timed out. Please retry.');
          _scheduleTransferCleanup(effectiveTransferId);
          AppToast.error('Connection timed out',
              detail: 'Check your network and try again.');
          _telemetry.event(effectiveTransferId, 'webrtc_wait_timeout', data: {
            'sessionId': sessionId,
            'forceRelay': attempt.forceRelay,
          });
          _telemetry.end(effectiveTransferId, 'timeout');
          return;
        }
      }
    }

    if (!connected) {
      _telemetry.end(effectiveTransferId, 'timeout');
      return;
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
        transferSessionId: sessionId,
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
      _telemetry
          .end(effectiveTransferId, 'failed', data: {'error': e.toString()});
    }
  }
}

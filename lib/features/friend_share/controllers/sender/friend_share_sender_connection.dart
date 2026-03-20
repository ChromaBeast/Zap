part of '../friend_share_controller.dart';

extension FriendShareSenderConnection on FriendShareController {
  Future<void> _establishConnectionAndSend(
    String friendUid,
    String acceptedDeviceId,
    String myDeviceId,
    List<_BatchFileDescriptor> files,
  ) async {
    final sessionId = await _sessionService.createSession(
      recipientUid: friendUid,
      recipientDeviceId: acceptedDeviceId,
      senderDeviceId: myDeviceId,
    );

    final targetDevice =
        await _deviceService.fetchDeviceForUser(friendUid, acceptedDeviceId);
    final sameLocalNetwork =
        _deviceService.isLikelySameLocalNetwork(targetDevice);
    final attempts = WebRTCConnectionStrategy.attemptsFor(
      sameLocalNetwork
          ? WebRTCTransportPreference.preferDirect
          : WebRTCTransportPreference.preferRelay,
    );

    await _connectForSend(
      files,
      friendUid,
      acceptedDeviceId,
      sessionId,
      attempts,
      sameLocalNetwork,
    );
    await _streamFilesOverConnection(files, acceptedDeviceId, sessionId);
  }

  Future<void> _connectForSend(
    List<_BatchFileDescriptor> files,
    String friendUid,
    String acceptedDeviceId,
    String sessionId,
    List<WebRTCConnectionAttempt> attempts,
    bool sameLocalNetwork,
  ) async {
    var connected = false;
    for (var i = 0; i < attempts.length; i += 1) {
      final attempt = attempts[i];
      for (final desc in files) {
        _update(
          desc.transferId,
          status: i == 0 ? attempt.waitingStatus : attempts[i - 1].retryStatus,
          detail: i == 0
              ? (sameLocalNetwork
                  ? 'Peer looks local, so trying direct ICE first.'
                  : 'Peer looks remote, so trying TURN first for reliability.')
              : attempts[i - 1].retryDetail,
        );
      }

      try {
        await _startAndAwaitConnection(
          files,
          friendUid,
          acceptedDeviceId,
          sessionId,
          attempt,
          sameLocalNetwork,
        );
        connected = true;
        break;
      } on TimeoutException {
        _telemetry.event(files.first.transferId, 'webrtc_wait_timeout', data: {
          'sessionId': sessionId,
          'forceRelay': attempt.forceRelay,
        });
        if (i == attempts.length - 1) rethrow;
      }
    }

    if (!connected) {
      throw TimeoutException('WebRTC connection timed out.');
    }

    _telemetry.event(files.first.transferId, 'webrtc_connected', data: {
      'sessionId': sessionId,
    });
  }

  Future<void> _startAndAwaitConnection(
    List<_BatchFileDescriptor> files,
    String friendUid,
    String acceptedDeviceId,
    String sessionId,
    WebRTCConnectionAttempt attempt,
    bool sameLocalNetwork,
  ) async {
    await _webRTCManager.waitForConnectionSlot(
      transferSessionId: sessionId,
      timeoutSeconds: 90,
    );
    await _webRTCManager.startConnection(
      acceptedDeviceId,
      targetUserId: friendUid,
      transferSessionId: sessionId,
      forceRelay: attempt.forceRelay,
      allowPrivateHostCandidates: sameLocalNetwork,
    );
    _telemetry.event(files.first.transferId, 'webrtc_wait_started', data: {
      'sessionId': sessionId,
      'targetUid': friendUid,
      'targetDeviceId': acceptedDeviceId,
      'forceRelay': attempt.forceRelay,
    });
    await _webRTCManager.waitUntilConnected(
      timeoutSeconds: 45,
      transferSessionId: sessionId,
    );
  }

  Future<void> _streamFilesOverConnection(
    List<_BatchFileDescriptor> files,
    String acceptedDeviceId,
    String sessionId,
  ) async {
    for (final (_, desc) in files.indexed) {
      _update(desc.transferId, status: 'Sending...');
      if (Get.isRegistered<NotificationService>()) {
        await Get.find<NotificationService>().showTransferStartedNotification(
          transferId: desc.transferId,
          fileName: desc.file.name,
          isDownload: false,
        );
      }
      try {
        await _webRTCManager.sendData(
          transferId: desc.transferId,
          transferSessionId: sessionId,
          name: desc.file.name,
          size: desc.file.size,
          createStream: (offset) {
            if (kIsWeb) {
              return desc.file.readStream ??
                  Stream.value(desc.file.bytes!.toList());
            }
            return File(desc.file.path!).openRead(offset);
          },
        );
        await _progressService.markDone(desc.transferId);
        _update(desc.transferId, status: 'Completed', progress: 1.0);
        if (Get.isRegistered<NotificationService>()) {
          await Get.find<NotificationService>().completeTransferNotification(
            transferId: desc.transferId,
            fileName: desc.file.name,
            isDownload: false,
          );
        }
        _scheduleCleanup(desc.transferId);
        _releaseTransferAdmissionFor(
          desc.transferId,
          reason: 'friend_send_completed',
        );
        _telemetry.end(desc.transferId, 'completed', data: {
          'targetDeviceId': acceptedDeviceId,
        });
      } catch (e) {
        _update(desc.transferId, status: 'Failed (send)', detail: e.toString());
        await _progressService.markCancelled(desc.transferId);
        if (Get.isRegistered<NotificationService>()) {
          await Get.find<NotificationService>()
              .cancelTransferNotification(desc.transferId);
        }
        _scheduleCleanup(desc.transferId);
        _releaseTransferAdmissionFor(
          desc.transferId,
          reason: 'friend_send_failed',
        );
        _telemetry
            .end(desc.transferId, 'failed', data: {'error': e.toString()});
      }
    }
  }
}

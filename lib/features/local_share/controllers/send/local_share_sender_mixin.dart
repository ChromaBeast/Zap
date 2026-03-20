part of '../local_share_controller.dart';

mixin _LocalShareSenderMixin on _LocalShareStateMixin {
  Future<void> sendToDevice(PlatformFile file, DeviceModel device) async {
    final transferId = '${DateTime.now().millisecondsSinceEpoch}';
    _addTransfer(transferId, file.name, isDownload: false);

    // Nudge own device so the receiver app comes to foreground.
    await _nudgeSelf(device.id, file.name);

    try {
      final myUid = _authService.currentUser?.uid;
      final myDeviceId = _deviceService.currentDeviceId;
      if (myUid == null || myDeviceId == null) {
        _update(transferId,
            status: 'Failed (prepare)', detail: 'Device not ready');
        return;
      }

      final sessionId = await _sessionService.createSession(
        recipientUid: myUid,
        recipientDeviceId: device.id,
        senderDeviceId: myDeviceId,
      );

      final attempts = WebRTCConnectionStrategy.attemptsFor(
        _deviceService.isLikelySameLocalNetwork(device)
            ? WebRTCTransportPreference.preferDirect
            : WebRTCTransportPreference.preferRelay,
      );
      final allowPrivateHostCandidates =
          _deviceService.isLikelySameLocalNetwork(device);

      var connected = false;
      for (var i = 0; i < attempts.length; i += 1) {
        final attempt = attempts[i];
        if (i == 0) {
          _update(transferId, status: attempt.waitingStatus);
        } else {
          _update(
            transferId,
            status: attempts[i - 1].retryStatus,
            detail: attempts[i - 1].retryDetail,
          );
        }

        try {
          await _webRTCManager.waitForConnectionSlot(
            transferSessionId: sessionId,
            timeoutSeconds: 90,
          );
          await _webRTCManager.startConnection(
            device.id,
            targetUserId: myUid,
            transferSessionId: sessionId,
            forceRelay: attempt.forceRelay,
            allowPrivateHostCandidates: allowPrivateHostCandidates,
          );
          await _webRTCManager.waitUntilConnected(
            timeoutSeconds: 30,
            transferSessionId: sessionId,
          );
          connected = true;
          break;
        } on TimeoutException {
          if (i == attempts.length - 1) rethrow;
        }
      }

      if (!connected) {
        throw TimeoutException('WebRTC connection timed out.');
      }

      _update(transferId, status: 'Waiting for acceptance...');
      if (Get.isRegistered<NotificationService>()) {
        await Get.find<NotificationService>().showTransferStartedNotification(
          transferId: transferId,
          fileName: file.name,
          isDownload: false,
        );
      }

      await _webRTCManager.sendData(
        transferId: transferId,
        transferSessionId: sessionId,
        name: file.name,
        size: file.size,
        createStream: (offset) {
          if (kIsWeb) {
            return file.readStream ?? Stream.value(file.bytes!.toList());
          } else {
            return File(file.path!).openRead(offset);
          }
        },
      );
      _update(transferId, status: 'Completed', progress: 1.0);
      if (Get.isRegistered<NotificationService>()) {
        await Get.find<NotificationService>().completeTransferNotification(
          transferId: transferId,
          fileName: file.name,
          isDownload: false,
        );
      }
    } on TimeoutException {
      _update(transferId,
          status: 'Failed (connect)',
          detail: 'Connection timed out. Please retry.');
      if (Get.isRegistered<NotificationService>()) {
        await Get.find<NotificationService>()
            .cancelTransferNotification(transferId);
      }
      _scheduleCleanup(transferId);
      AppToast.error('Connection timed out',
          detail: 'Check your network and try again.');
    } catch (e) {
      _update(transferId,
          status: 'Failed (connect)', detail: e.toString().split('\n').first);
      if (Get.isRegistered<NotificationService>()) {
        await Get.find<NotificationService>()
            .cancelTransferNotification(transferId);
      }
      Get.log('LocalShare: sendToDevice failed: $e');
    }
  }

  Future<void> _nudgeSelf(String deviceId, String filename) async {
    final lastNudge = _lastNudgeTimes[deviceId];
    if (lastNudge != null) {
      final elapsed = DateTime.now().difference(lastNudge).inSeconds;
      if (elapsed < _LocalShareStateMixin._nudgeDebounceSeconds) return;
    }
    try {
      final uid = _authService.currentUser?.uid;
      if (uid == null) return;
      await FirebaseFunctions.instance.httpsCallable('SocialNudge').call({
        'senderId': uid,
        'recipientUid': uid,
        'recipientDeviceId': deviceId,
        'filename': filename,
      });
      _lastNudgeTimes[deviceId] = DateTime.now();
    } catch (e) {
      Get.log('LocalShare: nudge failed (non-fatal): $e');
    }
  }
}

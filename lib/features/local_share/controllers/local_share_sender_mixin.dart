part of 'local_share_controller.dart';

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

      await _webRTCManager.startConnection(device.id,
          targetUserId: myUid, transferSessionId: sessionId);
      _update(transferId, status: 'Connecting...');
      await _webRTCManager.waitUntilConnected(timeoutSeconds: 30);
      _update(transferId, status: 'Waiting for acceptance...');

      await _webRTCManager.sendData(
        transferId: transferId,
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
    } on TimeoutException {
      _update(transferId,
          status: 'Failed (connect)',
          detail: 'Connection timed out. Please retry.');
      _scheduleCleanup(transferId);
      AppToast.error('Connection timed out',
          detail: 'Check your network and try again.');
    } catch (e) {
      _update(transferId,
          status: 'Failed (connect)',
          detail: e.toString().split('\n').first);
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

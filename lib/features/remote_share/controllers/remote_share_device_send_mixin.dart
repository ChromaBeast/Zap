part of 'remote_share_controller.dart';

mixin _RemoteShareDeviceSendMixin on _RemoteShareStateMixin, _RemoteShareNudgeMixin {
  Future<void> sendFileToDevice(DeviceModel device) async {
    try {
      if (_deviceService.currentDeviceId == null) {
        AppToast.error('Device not registered yet, try again');
        return;
      }
      final result = await FilePicker.platform
          .pickFiles(withReadStream: kIsWeb, allowMultiple: true);
      if (result == null) return;
      for (final file in result.files) {
        await _initiateTransfer(file, device);
      }
    } catch (e) {
      AppToast.error('Remote transfer failed', detail: e.toString());
      final id = _currentTransferId;
      if (id != null) {
        _updateTransfer(id, status: 'Failed (send)', detail: e.toString());
        _scheduleTransferCleanup(id);
      }
    }
  }

  @override
  Future<void> _initiateTransfer(PlatformFile file, DeviceModel device) async {
    final transferId = DateTime.now().millisecondsSinceEpoch.toString();
    _currentTransferId = transferId;
    _addTransfer({
      'id': transferId,
      'fileName': file.name,
      'status': 'Connecting...',
      'progress': 0.0,
      'isDownload': false,
    });
    await _sendSocialNudge(device.id, file.name);
    _updateTransfer(transferId, status: 'Connecting...');

    final myDeviceId = _deviceService.currentDeviceId;
    final myUid = _authService.currentUser?.uid;
    if (myDeviceId == null || myUid == null) {
      _updateTransfer(transferId,
          status: 'Failed (prepare)', detail: 'Device not ready');
      _scheduleTransferCleanup(transferId);
      return;
    }
    final sessionId = await _sessionService.createSession(
        recipientUid: myUid,
        recipientDeviceId: device.id,
        senderDeviceId: myDeviceId);
    await _webRTCManager.startConnection(
      device.id,
      targetUserId: myUid,
      transferSessionId: sessionId,
    );
    try {
      await _webRTCManager.waitUntilConnected(timeoutSeconds: 45);
    } on TimeoutException {
      _updateTransfer(transferId,
          status: 'Retrying (relay)...',
          detail: 'Attempting TURN fallback.');
      await _webRTCManager.startConnection(
        device.id,
        targetUserId: myUid,
        transferSessionId: sessionId,
        forceRelay: true,
      );
      try {
        await _webRTCManager.waitUntilConnected(timeoutSeconds: 45);
      } on TimeoutException {
        _updateTransfer(transferId,
            status: 'Failed (connect)',
            detail: 'Connection timed out. Please retry.');
        _scheduleTransferCleanup(transferId);
        AppToast.error('Connection timed out',
            detail: 'Check your network and try again.');
        _telemetry.end(transferId, 'timeout');
        return;
      }
    }
    _updateTransfer(transferId, status: 'Waiting for acceptance...');
    await _webRTCManager.sendData(
      transferId: transferId,
      name: file.name,
      size: file.size,
      createStream: (offset) => kIsWeb
          ? file.readStream ?? Stream.value(file.bytes!.toList())
          : File(file.path!).openRead(offset),
    );
  }
}

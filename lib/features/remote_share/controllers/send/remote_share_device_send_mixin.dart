part of '../remote_share_controller.dart';

mixin _RemoteShareDeviceSendMixin
    on _RemoteShareStateMixin, _RemoteShareNudgeMixin {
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
    _addTransfer(ActiveTransfer(
      id: transferId,
      fileName: file.name,
      status: 'Connecting...',
      progress: 0.0,
      isDownload: false,
    ));
    _telemetry.start(transferId, type: 'remote_device_send', context: {
      'targetDeviceId': device.id,
      'targetDeviceName': device.name,
      'fileName': file.name,
      'fileSize': file.size,
    });
    await _sendSocialNudge(device.id, file.name);
    _telemetry.event(transferId, 'device_nudged', data: {
      'targetDeviceId': device.id,
    });
    _updateTransfer(transferId, status: 'Connecting...');

    final myDeviceId = _deviceService.currentDeviceId;
    final myUid = _authService.currentUser?.uid;
    if (myDeviceId == null || myUid == null) {
      _updateTransfer(transferId,
          status: 'Failed (prepare)', detail: 'Device not ready');
      _scheduleTransferCleanup(transferId);
      _telemetry.end(transferId, 'no-device-id');
      return;
    }
    final sessionId = await _sessionService.createSession(
        recipientUid: myUid,
        recipientDeviceId: device.id,
        senderDeviceId: myDeviceId);
    _telemetry.event(transferId, 'session_created', data: {
      'sessionId': sessionId,
      'senderDeviceId': myDeviceId,
      'recipientDeviceId': device.id,
    });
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
        _updateTransfer(transferId, status: attempt.waitingStatus);
      } else {
        _telemetry.event(transferId, 'webrtc_wait_timeout', data: {
          'sessionId': sessionId,
          'forceRelay': attempts[i - 1].forceRelay,
        });
        _updateTransfer(
          transferId,
          status: attempts[i - 1].retryStatus,
          detail: attempts[i - 1].retryDetail,
        );
      }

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
      _telemetry.event(transferId, 'webrtc_wait_started', data: {
        'sessionId': sessionId,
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
          _updateTransfer(transferId,
              status: 'Failed (connect)',
              detail: 'Connection timed out. Please retry.');
          _scheduleTransferCleanup(transferId);
          AppToast.error('Connection timed out',
              detail: 'Check your network and try again.');
          _telemetry.event(transferId, 'webrtc_wait_timeout', data: {
            'sessionId': sessionId,
            'forceRelay': attempt.forceRelay,
          });
          _telemetry.end(transferId, 'timeout');
          return;
        }
      }
    }

    if (!connected) {
      _telemetry.end(transferId, 'timeout');
      return;
    }

    _updateTransfer(transferId, status: 'Waiting for acceptance...');
    _telemetry.event(transferId, 'webrtc_connected');
    try {
      await _webRTCManager.sendData(
        transferId: transferId,
        transferSessionId: sessionId,
        name: file.name,
        size: file.size,
        createStream: (offset) => kIsWeb
            ? file.readStream ?? Stream.value(file.bytes!.toList())
            : File(file.path!).openRead(offset),
      );
      _telemetry.end(transferId, 'completed');
    } catch (e) {
      _updateTransfer(transferId,
          status: 'Failed (send)', detail: e.toString());
      _scheduleTransferCleanup(transferId);
      _telemetry.end(transferId, 'failed', data: {
        'error': e.toString(),
      });
      rethrow;
    }
  }
}

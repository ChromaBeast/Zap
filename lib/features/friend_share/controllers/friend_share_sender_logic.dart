part of 'friend_share_controller.dart';

extension FriendShareSenderLogic on FriendShareController {
  Future<String?> _waitForAcceptance(
      String friendUid, String requestId, String effectiveId) async {
    final completer = Completer<String?>();
    StreamSubscription<DatabaseEvent>? sub;
    Timer? timeout;

    sub = _requestService.watchRequest(friendUid, requestId).listen((event) {
      final data = event.snapshot.value as Map?;
      if (data == null) return;
      final status = data['status'];
      if (status == 'accepted') {
        final deviceId = data['acceptedDeviceId'] as String?;
        sub?.cancel();
        timeout?.cancel();
        if (!completer.isCompleted) completer.complete(deviceId);
      } else if (status == 'rejected' || status == 'cancelled') {
        sub?.cancel();
        timeout?.cancel();
        if (!completer.isCompleted) completer.complete(null);
      }
    });

    timeout = Timer(const Duration(seconds: 60), () {
      sub?.cancel();
      if (!completer.isCompleted) completer.complete(null);
    });

    final acceptedDeviceId = await completer.future;
    if (Get.isDialogOpen ?? false) Get.back();
    return acceptedDeviceId;
  }

  Future<void> _handleRejectionOrTimeout(String friendUid, String requestId,
      Iterable<String> transferIds, String telemetryEndReason) async {
    _requestService.deleteRequest(requestId, recipientUid: friendUid);
    for (final id in transferIds) {
      await _progressService.markCancelled(id);
      _update(id, status: 'Rejected or timed out');
      _scheduleCleanup(id);
      _telemetry.end(id, telemetryEndReason);
    }
    AppToast.info('Friend did not accept the transfer');
  }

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

    await _webRTCManager.startConnection(acceptedDeviceId,
        targetUserId: friendUid, transferSessionId: sessionId);
    await _webRTCManager.waitUntilConnected(timeoutSeconds: 45);

    for (final (_, desc) in files.indexed) {
      _update(desc.transferId, status: 'Sending...');
      try {
        await _webRTCManager.sendData(
          transferId: desc.transferId,
          name: desc.file.name,
          size: desc.file.size,
          createStream: (offset) {
            if (kIsWeb) {
              return desc.file.readStream ??
                  Stream.value(desc.file.bytes!.toList());
            } else {
              return File(desc.file.path!).openRead(offset);
            }
          },
        );
        await _progressService.markDone(desc.transferId);
        _update(desc.transferId, status: 'Completed', progress: 1.0);
        _scheduleCleanup(desc.transferId);
        _telemetry.end(desc.transferId, 'completed');
      } catch (e) {
        _update(desc.transferId, status: 'Failed (send)', detail: e.toString());
        await _progressService.markCancelled(desc.transferId);
        _scheduleCleanup(desc.transferId);
        _telemetry.end(desc.transferId, 'failed', data: {'error': e.toString()});
      }
    }
  }
}

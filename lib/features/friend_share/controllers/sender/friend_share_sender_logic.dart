part of '../friend_share_controller.dart';

extension FriendShareSenderLogic on FriendShareController {
  Future<_AcceptanceResult> _waitForAcceptance(
      String friendUid, String requestId, String effectiveId) async {
    final completer = Completer<_AcceptanceResult>();
    StreamSubscription<TransferRequest?>? sub;
    Timer? timeout;

    sub = _requestService.watchRequest(friendUid, requestId).listen((event) {
      if (event == null) return;
      final status = event.status;
      if (status == TransferRequestStatus.accepted) {
        final deviceId = event.acceptedDeviceId;
        sub?.cancel();
        timeout?.cancel();
        if (!completer.isCompleted) {
          completer.complete(_AcceptanceResult.accepted(deviceId));
        }
      } else if (status == TransferRequestStatus.rejected) {
        sub?.cancel();
        timeout?.cancel();
        if (!completer.isCompleted) {
          completer.complete(const _AcceptanceResult.rejected());
        }
      } else if (status == TransferRequestStatus.cancelled) {
        sub?.cancel();
        timeout?.cancel();
        if (!completer.isCompleted) {
          completer.complete(const _AcceptanceResult.cancelled());
        }
      }
    });

    timeout = Timer(const Duration(seconds: 60), () {
      sub?.cancel();
      if (!completer.isCompleted) {
        completer.complete(const _AcceptanceResult.timedOut());
      }
    });

    return completer.future;
  }

  Future<void> _handleRejectionOrTimeout(String friendUid, String requestId,
      Iterable<String> transferIds, String telemetryEndReason) async {
    _requestService.deleteRequest(requestId, recipientUid: friendUid);
    for (final id in transferIds) {
      await _progressService.markCancelled(id);
      if (Get.isRegistered<NotificationService>()) {
        await Get.find<NotificationService>().cancelTransferNotification(id);
      }
      _update(id, status: 'Rejected or timed out');
      _scheduleCleanup(id);
      _telemetry.end(id, telemetryEndReason);
    }
    AppToast.info('Friend did not accept the transfer');
  }

  Future<void> _cancelPendingRequest(
      String friendUid, String requestId, Iterable<String> transferIds) async {
    for (final id in transferIds) {
      _update(id, status: 'Cancelling...');
      _setAction(id);
    }
    try {
      await _requestService.cancelRequest(requestId, recipientUid: friendUid);
      await _requestService.deleteRequest(requestId, recipientUid: friendUid);
    } catch (e) {
      for (final id in transferIds) {
        _update(id, status: 'Cancel failed', detail: e.toString());
        _setAction(id);
      }
      AppToast.error('Failed to cancel transfer', detail: e.toString());
      return;
    }

    for (final id in transferIds) {
      await _progressService.markCancelled(id);
      if (Get.isRegistered<NotificationService>()) {
        await Get.find<NotificationService>().cancelTransferNotification(id);
      }
      _update(id, status: 'Cancelled', detail: 'Cancelled by you');
      _scheduleCleanup(id);
      _telemetry.end(id, 'cancelled', data: {'reason': 'user_cancelled'});
    }
    AppToast.info('Transfer cancelled');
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

    final targetDevice =
        await _deviceService.fetchDeviceForUser(friendUid, acceptedDeviceId);
    final allowPrivateHostCandidates =
        _deviceService.isLikelySameLocalNetwork(targetDevice);
    final attempts = WebRTCConnectionStrategy.attemptsFor(
      allowPrivateHostCandidates
          ? WebRTCTransportPreference.preferDirect
          : WebRTCTransportPreference.preferRelay,
    );

    Future<void> connectWithAttempt(WebRTCConnectionAttempt attempt) async {
      await _webRTCManager.startConnection(
        acceptedDeviceId,
        targetUserId: friendUid,
        transferSessionId: sessionId,
        forceRelay: attempt.forceRelay,
        allowPrivateHostCandidates: allowPrivateHostCandidates,
      );
      _telemetry.event(files.first.transferId, 'webrtc_wait_started', data: {
        'sessionId': sessionId,
        'targetUid': friendUid,
        'targetDeviceId': acceptedDeviceId,
        'forceRelay': attempt.forceRelay,
      });
      await _webRTCManager.waitUntilConnected(timeoutSeconds: 45);
    }

    var connected = false;
    for (var i = 0; i < attempts.length; i += 1) {
      final attempt = attempts[i];
      for (final desc in files) {
        _update(
          desc.transferId,
          status: i == 0 ? attempt.waitingStatus : attempts[i - 1].retryStatus,
          detail: i == 0
              ? (_deviceService.isLikelySameLocalNetwork(targetDevice)
                  ? 'Peer looks local, so trying direct ICE first.'
                  : 'Peer looks remote, so trying TURN first for reliability.')
              : attempts[i - 1].retryDetail,
        );
      }

      try {
        await connectWithAttempt(attempt);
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
        if (Get.isRegistered<NotificationService>()) {
          await Get.find<NotificationService>().completeTransferNotification(
            transferId: desc.transferId,
            fileName: desc.file.name,
            isDownload: false,
          );
        }
        _scheduleCleanup(desc.transferId);
        _telemetry.end(desc.transferId, 'completed');
      } catch (e) {
        _update(desc.transferId, status: 'Failed (send)', detail: e.toString());
        await _progressService.markCancelled(desc.transferId);
        if (Get.isRegistered<NotificationService>()) {
          await Get.find<NotificationService>()
              .cancelTransferNotification(desc.transferId);
        }
        _scheduleCleanup(desc.transferId);
        _telemetry
            .end(desc.transferId, 'failed', data: {'error': e.toString()});
      }
    }
  }
}

enum _AcceptanceDecision { accepted, rejected, cancelled, timedOut }

class _AcceptanceResult {
  final _AcceptanceDecision decision;
  final String? deviceId;

  const _AcceptanceResult.accepted(this.deviceId)
      : decision = _AcceptanceDecision.accepted;
  const _AcceptanceResult.rejected()
      : decision = _AcceptanceDecision.rejected,
        deviceId = null;
  const _AcceptanceResult.cancelled()
      : decision = _AcceptanceDecision.cancelled,
        deviceId = null;
  const _AcceptanceResult.timedOut()
      : decision = _AcceptanceDecision.timedOut,
        deviceId = null;
}

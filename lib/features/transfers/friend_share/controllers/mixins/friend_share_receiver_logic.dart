part of '../friend_share_workflow.dart';

extension FriendShareReceiverLogic on FriendShareWorkflow {
  Future<bool> _ensureReceiverReadyForAccept({
    required String requestId,
    required String deviceId,
    required bool allowUiFeedback,
  }) async {
    final source = allowUiFeedback ? 'foreground' : 'notification_action';
    _telemetry.event(requestId, 'request_notification_seen', data: {
      'source': source,
    });

    final signalingReady = await _webRTCManager.waitForSignalingReady(
      deviceId: deviceId,
      timeout: allowUiFeedback
          ? const Duration(seconds: 2)
          : const Duration(milliseconds: 700),
    );
    if (signalingReady) {
      _telemetry.event(requestId, 'receiver_ready', data: {
        'source': source,
        'deviceId': deviceId,
      });
      return true;
    }

    _telemetry.event(requestId, 'notification_accept_deferred', data: {
      'source': source,
      'reason': 'signaling_not_ready',
      'deviceId': deviceId,
    });
    if (allowUiFeedback) {
      AppToast.info(
        'Device not ready',
        detail: 'Open AppResources and try accepting again in a moment.',
      );
    }
    return false;
  }

  Future<bool> _acceptRequest(
    TransferRequest request, {
    List<TransferRequestFile>? acceptedFiles,
    bool allowUiFeedback = true,
  }) async {
    if (!_requestActionsInFlight.add(request.id)) {
      return false;
    }

    final deviceId = _deviceService.currentDeviceId;
    if (deviceId == null) {
      if (allowUiFeedback) {
        AppToast.error(
          'Device not ready',
          detail: 'Please try again in a moment.',
        );
      }
      _requestActionsInFlight.remove(request.id);
      return false;
    }

    final requestId = request.id;
    if (!_tryAcquireTransferAdmission(
      context: 'friend_receive:$requestId',
      kind: WebRTCTransferAdmissionKind.receive,
    )) {
      _requestActionsInFlight.remove(request.id);
      return false;
    }

    final files = acceptedFiles ?? request.files;
    if (files.isNotEmpty) {
      _webRTCManager.setAutoAcceptForCount(files.length);
    } else {
      _webRTCManager.setAutoAcceptNext();
    }

    final ready = await _ensureReceiverReadyForAccept(
      requestId: requestId,
      deviceId: deviceId,
      allowUiFeedback: allowUiFeedback,
    );
    if (!ready) {
      _webRTCManager.clearAutoAccept();
      _releaseIncomingRequestAdmission(
        requestId,
        reason: 'friend_receive_not_ready',
      );
      _requestActionsInFlight.remove(request.id);
      return false;
    }

    final accepted = await _submitAcceptedRequest(
      request: request,
      requestId: requestId,
      deviceId: deviceId,
      files: files,
      allowUiFeedback: allowUiFeedback,
    );
    if (!accepted) {
      return false;
    }

    if (files.isNotEmpty) {
      _watchFriendShareAcceptedFiles(
        this,
        senderUid: request.senderId,
        senderLabel: request.senderName ?? request.senderId,
        files: files,
      );
    } else {
      _watchFriendShareSingleFile(
        this,
        request: request,
        senderUid: request.senderId,
        senderLabel: request.senderName ?? request.senderId,
      );
    }

    if (allowUiFeedback) {
      AppToast.info(
        'Waiting for sender connection...',
        detail: 'Transfer accepted',
      );
    }
    _requestActionsInFlight.remove(request.id);
    return true;
  }

  Future<bool> _submitAcceptedRequest({
    required TransferRequest request,
    required String requestId,
    required String deviceId,
    required List<TransferRequestFile> files,
    required bool allowUiFeedback,
  }) async {
    try {
      _telemetry.event(request.id, 'accepting');
      await _requestService.acceptRequest(
        request.id,
        deviceId,
        acceptedSenderTransferIds: files
            .map((file) => file.senderTransferId)
            .whereType<String>()
            .toList(),
      );
      _telemetry.event(request.id, 'request_accepted', data: {
        'deviceId': deviceId,
      });
      return true;
    } on FirebaseFunctionsException catch (e) {
      _releaseIncomingRequestAdmission(
        requestId,
        reason: 'friend_receive_accept_failed',
      );
      if (e.code == 'failed-precondition' ||
          e.code == 'not-found' ||
          e.code == 'permission-denied') {
        if (allowUiFeedback) {
          AppToast.info(
            'Request already handled',
            detail: 'Another device accepted or rejected it.',
          );
        }
      } else {
        if (allowUiFeedback) {
          AppToast.error('Accept failed', detail: e.message ?? e.code);
        }
        AppResources.log('FriendShare: acceptRequest failed: ${e.code} ${e.message}');
      }
    } catch (e) {
      _releaseIncomingRequestAdmission(
        requestId,
        reason: 'friend_receive_accept_failed',
      );
      if (allowUiFeedback) {
        ErrorFeedbackMapper.showToast(
          e,
          fallbackTitle: 'Accept failed',
          fallbackDetail: 'Could not accept the transfer request.',
        );
      }
      AppResources.log('FriendShare: acceptRequest failed: $e');
    }

    _requestActionsInFlight.remove(request.id);
    return false;
  }
}

part of '../friend_share_workflow.dart';

extension FriendShareReceiverLogic on FriendShareWorkflow {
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
      _handledRequestIds.remove(request.id);
      _transfers.remove(_requestTransferId(request.id));
      _requestActionsInFlight.remove(request.id);
      return false;
    }

    final requestId = request.id;
    if (!_tryAcquireTransferAdmission(
      context: 'friend_receive:$requestId',
      kind: WebRTCTransferAdmissionKind.receive,
    )) {
      _handledRequestIds.remove(request.id);
      _transfers.remove(_requestTransferId(request.id));
      _requestActionsInFlight.remove(request.id);
      return false;
    }

    final files = acceptedFiles ?? request.files;
    await _ensureReceivePlanForAcceptedRequest(
      request: request,
      files: files,
    );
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
      _handledRequestIds.remove(request.id);
      _transfers.remove(_requestTransferId(request.id));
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
        requestId: request.id,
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
        'Waiting for sender connection…',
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
    } on ZapCallableException catch (e) {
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
          AppToast.error('Accept failed', detail: e.message);
        }
        Zap.log('FriendShare: acceptRequest failed: ${e.code} ${e.message}');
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
      Zap.log('FriendShare: acceptRequest failed: $e');
    }

    _handledRequestIds.remove(request.id);
    _transfers.remove(_requestTransferId(request.id));
    _requestActionsInFlight.remove(request.id);
    return false;
  }
}

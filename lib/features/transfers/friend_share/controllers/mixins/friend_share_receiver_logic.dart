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
          AppCopy.text('uifc966021'),
          detail: AppCopy.text('uiae9f3da4'),
        );
      }
      _forgetAcceptAttempt(request);
      return false;
    }

    final requestId = request.id;
    if (!_tryAcquireTransferAdmission(
      context: 'friend_receive:$requestId',
      kind: WebRTCTransferAdmissionKind.receive,
    )) {
      _forgetAcceptAttempt(request);
      return false;
    }

    final files = acceptedFiles ?? request.files;
    await _ensureReceivePlanForAcceptedRequest(
      request: request,
      files: files,
    );
    _webRTCManager.approveIncomingFiles(
      approvedIncomingFiles(request, files),
      senderUid: request.senderId,
    );

    final ready = await _ensureReceiverReadyForAccept(
      requestId: requestId,
      deviceId: deviceId,
      allowUiFeedback: allowUiFeedback,
    );
    if (!ready) {
      _withdrawApproval(request, files);
      _releaseIncomingRequestAdmission(
        requestId,
        reason: 'friend_receive_not_ready',
      );
      _forgetAcceptAttempt(request);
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
      _withdrawApproval(request, files);
      return false;
    }

    _watchAcceptedRequest(request, files);

    if (allowUiFeedback) {
      AppToast.info(
        AppCopy.text('ui9021f278'),
        detail: AppCopy.text('ui92243173'),
      );
    }
    _requestActionsInFlight.remove(request.id);
    return true;
  }

  /// Nothing was accepted, so the sender must not be let in unasked later.
  void _withdrawApproval(
    TransferRequest request,
    List<TransferRequestFile> files,
  ) =>
      _webRTCManager.revokeIncomingFiles(
        approvedIncomingFiles(request, files),
        senderUid: request.senderId,
      );

  void _forgetAcceptAttempt(TransferRequest request) {
    _handledRequestIds.remove(request.id);
    _transfers.remove(_requestTransferId(request.id));
    _requestActionsInFlight.remove(request.id);
  }

  void _watchAcceptedRequest(
    TransferRequest request,
    List<TransferRequestFile> files,
  ) {
    final senderLabel = _requestSenderLabel(request);
    if (files.isNotEmpty) {
      _watchFriendShareAcceptedFiles(
        this,
        requestId: request.id,
        senderUid: request.senderId,
        senderLabel: senderLabel,
        files: files,
      );
    } else {
      _watchFriendShareSingleFile(
        this,
        request: request,
        senderUid: request.senderId,
        senderLabel: senderLabel,
      );
    }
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
            AppCopy.text('ui6c1f346c'),
            detail: AppCopy.text('ui4896335f'),
          );
        }
      } else {
        if (allowUiFeedback) {
          AppToast.error(AppCopy.text('ui14d643a6'), detail: e.message);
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
          fallbackTitle: AppCopy.text('ui14d643a6'),
          fallbackDetail: AppCopy.text('ui433d7a46'),
        );
      }
      Zap.log('FriendShare: acceptRequest failed: $e');
    }

    _forgetAcceptAttempt(request);
    return false;
  }
}

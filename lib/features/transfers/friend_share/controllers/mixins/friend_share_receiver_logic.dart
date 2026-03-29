part of '../friend_share_controller.dart';

extension FriendShareReceiverLogic on FriendShareController {
  Future<void> _acceptRequest(
    TransferRequest request, {
    List<TransferRequestFile>? acceptedFiles,
  }) async {
    if (!_requestActionsInFlight.add(request.id)) {
      return;
    }

    final deviceId = _deviceService.currentDeviceId;
    if (deviceId == null) {
      AppToast.error(
        'Device not ready',
        detail: 'Please try again in a moment.',
      );
      _requestActionsInFlight.remove(request.id);
      return;
    }

    final requestId = request.id;
    if (!_tryAcquireTransferAdmission(
      context: 'friend_receive:$requestId',
      kind: WebRTCTransferAdmissionKind.receive,
      transferId: requestId,
    )) {
      _requestActionsInFlight.remove(request.id);
      return;
    }

    final files = acceptedFiles ?? request.files;
    if (files.isNotEmpty) {
      _webRTCManager.setAutoAcceptForCount(files.length);
    } else {
      _webRTCManager.setAutoAcceptNext();
    }

    final accepted = await _submitAcceptedRequest(
      request: request,
      requestId: requestId,
      deviceId: deviceId,
      files: files,
    );
    if (!accepted) {
      return;
    }

    if (files.isNotEmpty) {
      _watchFriendShareAcceptedFiles(
        this,
        requestId: requestId,
        senderUid: request.senderId,
        senderLabel: request.senderName ?? request.senderId,
        files: files,
      );
    } else {
      _watchFriendShareSingleFile(
        this,
        request: request,
        requestId: requestId,
        senderUid: request.senderId,
        senderLabel: request.senderName ?? request.senderId,
      );
    }

    AppToast.info('Waiting for connection...', detail: 'Transfer accepted');
    _requestActionsInFlight.remove(request.id);
  }

  Future<bool> _submitAcceptedRequest({
    required TransferRequest request,
    required String requestId,
    required String deviceId,
    required List<TransferRequestFile> files,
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
      return true;
    } on FirebaseFunctionsException catch (e) {
      _releaseTransferAdmissionFor(
        requestId,
        reason: 'friend_receive_accept_failed',
      );
      if (e.code == 'failed-precondition' ||
          e.code == 'not-found' ||
          e.code == 'permission-denied') {
        AppToast.info(
          'Request already handled',
          detail: 'Another device accepted or rejected it.',
        );
      } else {
        AppToast.error('Accept failed', detail: e.message ?? e.code);
        Get.log('FriendShare: acceptRequest failed: ${e.code} ${e.message}');
      }
    } catch (e) {
      _releaseTransferAdmissionFor(
        requestId,
        reason: 'friend_receive_accept_failed',
      );
      AppToast.error('Accept failed', detail: e.toString());
      Get.log('FriendShare: acceptRequest failed: $e');
    }

    _requestActionsInFlight.remove(request.id);
    return false;
  }
}

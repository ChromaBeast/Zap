part of '../remote_share_controller.dart';

mixin _RemoteShareFriendSendMixin
    on
        _RemoteShareStateMixin,
        _RemoteSharePreflightMixin,
        _RemoteShareNudgeMixin {
  Future<void> initiateTransferByEmail(ShareableFile file, String email) async {
    try {
      Get.dialog(const Center(child: CircularProgressIndicator()),
          barrierDismissible: false);
      final user = await _requestService.searchUserByEmail(email);
      Get.back();
      if (user == null) {
        AppToast.error('User with email $email not found');
        return;
      }
      await initiateUserTransfer(file, user['uid']!);
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      AppToast.error('Failed to resolve user', detail: e.toString());
    }
  }

  Future<void> initiateUserTransfer(ShareableFile file, String targetUid) async {
    if (!await _preflightFriendTransfer(file, targetUid)) return;

    final transferId = DateTime.now().millisecondsSinceEpoch.toString();
    _currentTransferId = transferId;
    _addTransfer(ActiveTransfer(
      id: transferId,
      fileName: file.name,
      status: 'Preparing...',
      progress: 0.0,
      isDownload: false,
    ));
    _telemetry.start(transferId, type: 'remote_friend_send', context: {
      'targetUid': targetUid,
      'fileName': file.name,
      'fileSize': file.size,
    });

    final rateWait = _requestService.rateLimitRemaining(targetUid);
    if (rateWait != null) {
      _applyRateLimitToTransfer(transferId, targetUid,
          retryAfter: rateWait, serverTriggered: false);
      return;
    }

    try {
      _updateTransfer(transferId, status: 'Notifying friend...');
      await _sendFriendNudge(targetUid, file.name);
      _telemetry.event(transferId, 'friend_nudged', data: {
        'targetUid': targetUid,
      });
      _updateTransfer(transferId, status: 'Creating request...');
      final requestId = await _requestService.sendRequest(
          recipientUid: targetUid, fileName: file.name, fileSize: file.size);
      _requestService.recordRequestSent(targetUid);
      _telemetry
          .event(transferId, 'request_sent', data: {'requestId': requestId});

      Get.dialog(const Center(child: CircularProgressIndicator()),
          barrierDismissible: false);

      StreamSubscription<TransferRequest?>? streamSub;
      Timer? fallbackTimer;
      void cancelListeners() {
        streamSub?.cancel();
        fallbackTimer?.cancel();
      }

      streamSub =
          _requestService.watchRequest(targetUid, requestId).listen((event) {
        if (event == null) return;
        final status = event.status;
        _telemetry.event(transferId, 'request_status_changed', data: {
          'requestId': requestId,
          'status': status,
          'acceptedDeviceId': event.acceptedDeviceId,
        });
        if (status == TransferRequestStatus.accepted &&
            event.acceptedDeviceId != null) {
          cancelListeners();
          Get.back();
          _requestService.deleteRequest(requestId, recipientUid: targetUid);
          _startTransferToUserDevice(file, targetUid, event.acceptedDeviceId!,
              transferId: transferId);
        } else if (status == TransferRequestStatus.rejected) {
          cancelListeners();
          _requestService.deleteRequest(requestId, recipientUid: targetUid);
          Get.back();
          _updateTransfer(transferId, status: 'Rejected');
          _scheduleTransferCleanup(transferId);
          AppToast.info('Transfer rejected by recipient');
          _telemetry.end(transferId, 'rejected');
        } else if (status == TransferRequestStatus.accepted) {
          cancelListeners();
          _requestService.deleteRequest(requestId, recipientUid: targetUid);
          Get.back();
          _updateTransfer(transferId, status: 'Failed (request)');
          _scheduleTransferCleanup(transferId);
          AppToast.error('Accepted request missing target device');
          _telemetry.end(transferId, 'failed',
              data: {'reason': 'accepted_device_missing'});
        }
      }, onError: (Object error) {
        cancelListeners();
        if (Get.isDialogOpen ?? false) Get.back();

        if (_requestService.isPermissionDeniedReadError(error)) {
          _updateTransfer(
            transferId,
            status: 'Request unavailable',
            detail: 'Permission denied while checking request status.',
          );
          _scheduleTransferCleanup(transferId);
          AppToast.info('Transfer request is no longer available');
          _telemetry.end(transferId, 'request_unavailable',
              data: {'error': error.toString()});
          return;
        }

        _updateTransfer(
          transferId,
          status: 'Failed (request)',
          detail: error.toString(),
        );
        _scheduleTransferCleanup(transferId);
        AppToast.error('Failed to read request status',
            detail: error.toString());
        _telemetry.end(transferId, 'failed', data: {
          'reason': 'request_watch_failed',
          'error': error.toString()
        });
      });

      fallbackTimer = Timer(const Duration(seconds: 60), () {
        streamSub?.cancel();
        if (Get.isDialogOpen ?? false) Get.back();
        _updateTransfer(transferId, status: 'No response');
        _scheduleTransferCleanup(transferId);
        AppToast.info('No response from recipient');
        _telemetry.end(transferId, 'timeout');
      });
    } on FirebaseFunctionsException catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      if (e.code == 'resource-exhausted') {
        _applyRateLimitToTransfer(transferId, targetUid, serverTriggered: true);
        return;
      }
      _updateTransfer(transferId,
          status: 'Failed (request)', detail: e.message ?? e.code);
      _scheduleTransferCleanup(transferId);
      AppToast.error('Failed to send request',
          detail: e.message ?? e.toString());
      _telemetry.end(transferId, 'failed',
          data: {'code': e.code, 'message': e.message});
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      _updateTransfer(transferId,
          status: 'Failed (request)', detail: e.toString());
      _scheduleTransferCleanup(transferId);
      AppToast.error('Failed to send request', detail: e.toString());
      _telemetry.end(transferId, 'failed', data: {'error': e.toString()});
    }
  }
}

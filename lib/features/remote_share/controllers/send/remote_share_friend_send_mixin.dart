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

  Future<void> initiateUserTransfer(
    ShareableFile file,
    String targetUid, {
    String? transferId,
  }) async {
    if (!await _preflightFriendTransfer(file, targetUid)) return;

    final effectiveTransferId =
        transferId ?? DateTime.now().millisecondsSinceEpoch.toString();
    _currentTransferId = effectiveTransferId;
    _transferCleanupTimers[effectiveTransferId]?.cancel();
    _transferCleanupTimers.remove(effectiveTransferId);
    _setTransferActions(effectiveTransferId);
    _addTransfer(ActiveTransfer(
      id: effectiveTransferId,
      fileName: file.name,
      status: 'Preparing...',
      progress: 0.0,
      isDownload: false,
    ));
    _telemetry.start(effectiveTransferId, type: 'remote_friend_send', context: {
      'targetUid': targetUid,
      'fileName': file.name,
      'fileSize': file.size,
    });

    void scheduleRetry({String label = 'Retry'}) {
      _setTransferActions(
        effectiveTransferId,
        primaryLabel: label,
        primaryAction: () {
          _setTransferActions(effectiveTransferId);
          unawaited(initiateUserTransfer(
            file,
            targetUid,
            transferId: effectiveTransferId,
          ));
        },
        secondaryLabel: 'Dismiss',
        secondaryAction: () {
          _transferCleanupTimers.remove(effectiveTransferId)?.cancel();
          _activeRemoteTransfers.removeWhere(
            (transfer) => transfer.id == effectiveTransferId,
          );
        },
      );
    }

    final rateWait = _requestService.rateLimitRemaining(targetUid);
    if (rateWait != null) {
      _applyRateLimitToTransfer(effectiveTransferId, targetUid,
          retryAfter: rateWait, serverTriggered: false);
      return;
    }

    try {
      _updateTransfer(effectiveTransferId, status: 'Creating request...');
      unawaited(
        _sendFriendNudge(targetUid, file.name).then((_) {
          _telemetry.event(effectiveTransferId, 'friend_nudged', data: {
            'targetUid': targetUid,
          });
        }).catchError((Object error, StackTrace stackTrace) {
          _telemetry.event(effectiveTransferId, 'friend_nudge_failed', data: {
            'targetUid': targetUid,
            'error': error.toString(),
          });
        }),
      );
      final requestId = await _requestService.sendRequest(
          recipientUid: targetUid, fileName: file.name, fileSize: file.size);
      _requestService.recordRequestSent(targetUid);
      _telemetry.event(
        effectiveTransferId,
        'request_sent',
        data: {'requestId': requestId},
      );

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
        _telemetry.event(effectiveTransferId, 'request_status_changed', data: {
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
              transferId: effectiveTransferId);
        } else if (status == TransferRequestStatus.rejected) {
          cancelListeners();
          _requestService.deleteRequest(requestId, recipientUid: targetUid);
          Get.back();
          _updateTransfer(effectiveTransferId, status: 'Rejected');
          scheduleRetry(label: 'Send again');
          AppToast.info('Transfer rejected by recipient');
          _telemetry.end(effectiveTransferId, 'rejected');
        } else if (status == TransferRequestStatus.accepted) {
          cancelListeners();
          _requestService.deleteRequest(requestId, recipientUid: targetUid);
          Get.back();
          _updateTransfer(effectiveTransferId, status: 'Failed (request)');
          scheduleRetry();
          AppToast.error('Accepted request missing target device');
          _telemetry.end(effectiveTransferId, 'failed',
              data: {'reason': 'accepted_device_missing'});
        }
      }, onError: (Object error) {
        cancelListeners();
        if (Get.isDialogOpen ?? false) Get.back();

        if (_requestService.isPermissionDeniedReadError(error)) {
          _updateTransfer(
            effectiveTransferId,
            status: 'Request unavailable',
            detail: 'Permission denied while checking request status.',
          );
          scheduleRetry();
          AppToast.info('Transfer request is no longer available');
          _telemetry.end(effectiveTransferId, 'request_unavailable',
              data: {'error': error.toString()});
          return;
        }

        _updateTransfer(
          effectiveTransferId,
          status: 'Failed (request)',
          detail: error.toString(),
        );
        scheduleRetry();
        AppToast.error('Failed to read request status',
            detail: error.toString());
        _telemetry.end(effectiveTransferId, 'failed', data: {
          'reason': 'request_watch_failed',
          'error': error.toString()
        });
      });

      fallbackTimer = Timer(const Duration(seconds: 60), () {
        streamSub?.cancel();
        if (Get.isDialogOpen ?? false) Get.back();
        _updateTransfer(effectiveTransferId, status: 'No response');
        scheduleRetry();
        AppToast.info('No response from recipient');
        _telemetry.end(effectiveTransferId, 'timeout');
      });
    } on FirebaseFunctionsException catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      if (e.code == 'resource-exhausted') {
        _applyRateLimitToTransfer(
          effectiveTransferId,
          targetUid,
          serverTriggered: true,
        );
        return;
      }
      _updateTransfer(effectiveTransferId,
          status: 'Failed (request)', detail: e.message ?? e.code);
      scheduleRetry();
      AppToast.error('Failed to send request',
          detail: e.message ?? e.toString());
      _telemetry.end(effectiveTransferId, 'failed',
          data: {'code': e.code, 'message': e.message});
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      _updateTransfer(effectiveTransferId,
          status: 'Failed (request)', detail: e.toString());
      scheduleRetry();
      AppToast.error('Failed to send request', detail: e.toString());
      _telemetry
          .end(effectiveTransferId, 'failed', data: {'error': e.toString()});
    }
  }
}

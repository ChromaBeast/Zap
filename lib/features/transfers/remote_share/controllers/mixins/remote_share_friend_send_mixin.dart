part of '../remote_share_workflow.dart';

mixin _RemoteShareFriendSendMixin
    on
        _RemoteShareStateMixin,
        _RemoteSharePreflightMixin,
        _RemoteShareNudgeMixin,
        _RemoteShareFriendSendActionsMixin,
        _RemoteShareFriendSendFailureMixin {
  @override
  Future<void> initiateUserTransfer(
    ShareableFile file,
    String targetUid, {
    String? transferId,
  }) async {
    if (!_ensureAuthenticatedForSend()) return;
    if (!await _preflightFriendTransfer(file, targetUid)) return;
    final friend = _friendsService.friends
        .firstWhereOrNull((item) => item.friendUserId == targetUid);
    final targetLabel = friend?.friendDisplayName.trim().isNotEmpty == true
        ? friend!.friendDisplayName
        : friend?.friendEmail ?? targetUid;
    final effectiveTransferId =
        transferId ?? DateTime.now().millisecondsSinceEpoch.toString();
    _currentTransferId = effectiveTransferId;
    _transferCleanupTimers[effectiveTransferId]?.cancel();
    _transferCleanupTimers.remove(effectiveTransferId);
    _setTransferActions(effectiveTransferId);
    _addTransfer(ActiveTransfer(
      id: effectiveTransferId,
      fileName: file.name,
      status: 'Preparing…',
      progress: 0.0,
      isDownload: false,
      targetLabel: targetLabel,
      batchIndex: 1,
      batchCount: 1,
      phase: TransferUiPhase.preparing,
    ));
    _telemetry.start(effectiveTransferId, type: 'remote_friend_send', context: {
      'targetUid': targetUid,
      'fileName': file.name,
      'fileSize': file.size,
    });
    final rateWait = _requestService.rateLimitRemaining(targetUid);
    if (rateWait != null) {
      _applyRateLimitToTransfer(
        effectiveTransferId,
        targetUid,
        retryAfter: rateWait,
        serverTriggered: false,
      );
      return;
    }

    try {
      _rememberRemoteFriendRecovery(
        file,
        targetUid,
        transferId: effectiveTransferId,
        displayName: targetLabel,
      );
      _updateTransfer(
        effectiveTransferId,
        status: 'Creating request…',
        targetLabel: targetLabel,
        batchIndex: 1,
        batchCount: 1,
        phase: TransferUiPhase.waiting,
      );
      final progressNodeFuture = _progressService.createProgressNode(
        transferId: effectiveTransferId,
        recipientUid: targetUid,
        fileName: file.name,
        fileSize: file.size,
      );
      _watchTransferRuntime(
        transferId: effectiveTransferId,
        senderUid: _authService.currentUser?.uid ?? '',
      );
      final dispatch = await _orchestration.ensureFriendRequest(
        recipientUid: targetUid,
        fileName: file.name,
        fileSize: file.size,
        senderTransferId: effectiveTransferId,
        files: [
          TransferRequestFile(
            fileName: file.name,
            fileSize: file.size,
            senderTransferId: effectiveTransferId,
            relativePath: file.normalizedRelativePath,
          ),
        ],
        sendNudge: (requestId) => _sendFriendNudge(
          targetUid,
          file.name,
          requestId: requestId,
          fileCount: 1,
          totalSize: file.size,
        ),
      );
      final requestId = dispatch.requestId;
      Zap.dialog(const Center(child: CircularProgressIndicator()),
          barrierDismissible: false);
      StreamSubscription<TransferRequest?>? streamSub;
      Timer? fallbackTimer;
      void closeWaiters() {
        streamSub?.cancel();
        fallbackTimer?.cancel();
        if (Zap.isDialogOpen ?? false) Zap.back();
      }

      streamSub = _requestService.watchRequest(targetUid, requestId).listen(
        (event) async {
          if (event == null) return;
          if (event.status == TransferRequestStatus.accepted &&
              event.acceptedDeviceId != null) {
            closeWaiters();
            _orchestration.markRequestResolved(requestId);
            await progressNodeFuture;
            unawaited(_progressService.markAccepted(effectiveTransferId));
            unawaited(_progressService.markConnecting(effectiveTransferId));
            _clearRemoteRecovery([effectiveTransferId]);
            _startTransferToUserDevice(
              file,
              targetUid,
              event.acceptedDeviceId!,
              transferId: effectiveTransferId,
              friendRequestId: requestId,
            );
            return;
          }
          if (event.status == TransferRequestStatus.rejected) {
            closeWaiters();
            _orchestration.markRequestResolved(requestId);
            unawaited(
              _progressService.markCancelled(effectiveTransferId),
            );
            _failRemoteFriendTransfer(
              file: file,
              targetUid: targetUid,
              transferId: effectiveTransferId,
              status: 'Rejected',
              detail: 'Transfer rejected by recipient.',
              telemetryEnd: 'rejected',
              retryLabel: 'Send again',
              toastTitle: 'Transfer rejected by recipient',
              infoToast: true,
            );
            return;
          }
          if (event.status == TransferRequestStatus.accepted) {
            closeWaiters();
            _orchestration.markRequestResolved(requestId);
            _failRemoteFriendTransfer(
              file: file,
              targetUid: targetUid,
              transferId: effectiveTransferId,
              status: 'Failed (request)',
              detail: 'Accepted request missing target device.',
              telemetryEnd: 'failed',
              telemetryData: {'reason': 'accepted_device_missing'},
              toastTitle: 'Accepted request missing target device',
            );
          }
        },
        onError: (Object error) {
          closeWaiters();
          final unavailable =
              _requestService.isPermissionDeniedReadError(error);
          _failRemoteFriendTransfer(
            file: file,
            targetUid: targetUid,
            transferId: effectiveTransferId,
            status: unavailable ? 'Request unavailable' : 'Failed (request)',
            detail: unavailable
                ? 'Permission denied while checking request status.'
                : error.toString(),
            telemetryEnd: unavailable ? 'request_unavailable' : 'failed',
            telemetryData: {'error': error.toString()},
            toastTitle: unavailable
                ? 'Transfer request is no longer available'
                : 'Failed to read request status',
            toastDetail: unavailable ? null : error.toString(),
            infoToast: unavailable,
          );
        },
      );
      fallbackTimer = Timer(const Duration(seconds: 60), () {
        closeWaiters();
        _orchestration.markRequestResolved(requestId);
        _failRemoteFriendTransfer(
          file: file,
          targetUid: targetUid,
          transferId: effectiveTransferId,
          status: 'No response',
          detail: 'No response from recipient.',
          telemetryEnd: 'timeout',
          toastTitle: 'No response from recipient',
          infoToast: true,
        );
      });
    } on ZapCallableException catch (e) {
      if (Zap.isDialogOpen ?? false) Zap.back();
      if (e.code == 'resource-exhausted') {
        _applyRateLimitToTransfer(effectiveTransferId, targetUid,
            serverTriggered: true);
        return;
      }
      _failRemoteFriendTransfer(
        file: file,
        targetUid: targetUid,
        transferId: effectiveTransferId,
        status: 'Failed (request)',
        detail: e.message,
        telemetryEnd: 'failed',
        telemetryData: {'code': e.code, 'message': e.message},
        toastTitle: 'Failed to send request',
        toastDetail: e.toString(),
      );
    } catch (e) {
      if (Zap.isDialogOpen ?? false) Zap.back();
      _failRemoteFriendTransfer(
        file: file,
        targetUid: targetUid,
        transferId: effectiveTransferId,
        status: 'Failed (request)',
        detail: e.toString(),
        telemetryEnd: 'failed',
        telemetryData: {'error': e.toString()},
        toastTitle: 'Failed to send request',
        toastDetail: e.toString(),
      );
    }
  }
}


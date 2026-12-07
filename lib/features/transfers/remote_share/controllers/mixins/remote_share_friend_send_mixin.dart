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
      Zap.dialog(const Center(child: AppProgressIndicator()),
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
              detail: AppCopy.text('ui567eaecc'),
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
              detail: AppCopy.text('ui5717ee8e'),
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
            detail: unavailable ? AppCopy.text('ui9b839d1') : error.toString(),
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
          detail: AppCopy.text('ui28765aea'),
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

mixin _RemoteShareFriendSendLookupMixin
    on
        _RemoteShareStateMixin,
        _RemoteSharePreflightMixin,
        _RemoteShareNudgeMixin {
  Future<void> initiateTransferByEmail(ShareableFile file, String email) async {
    if (sendMode.value == TransferSendMode.local) {
      AppToast.info(AppCopy.text('ui6d441aba'),
          detail: AppCopy.text('ui9620257b'));
      return;
    }
    try {
      Zap.dialog(const Center(child: AppProgressIndicator()),
          barrierDismissible: false);
      final user = await _requestService.searchUserByEmail(email);
      Zap.back();
      if (user == null) {
        AppToast.error(AppCopy.text('ui6e664a47', [(email).toString()]));
        return;
      }
      await initiateUserTransfer(file, user['uid']!);
    } catch (e) {
      if (Zap.isDialogOpen ?? false) Zap.back();
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui4593fae8'),
        fallbackDetail: AppCopy.text('ui6631dde3'),
      );
    }
  }
}

mixin _RemoteShareFriendSendActionsMixin on _RemoteShareStateMixin {
  void _scheduleRemoteFriendRetry({
    required ShareableFile file,
    required String targetUid,
    required String transferId,
    String label = 'Retry',
  }) {
    _setTransferActions(
      transferId,
      primaryLabel: label,
      primaryAction: () {
        _setTransferActions(transferId);
        unawaited(initiateUserTransfer(
          file,
          targetUid,
          transferId: transferId,
        ));
      },
      secondaryLabel: AppCopy.text('ui265915f3'),
      secondaryAction: () {
        _clearRemoteRecovery([transferId]);
        _dismissRemoteTransfer(this, transferId);
      },
    );
  }
}

mixin _RemoteShareFriendSendTransferMixin
    on
        _RemoteShareStateMixin,
        _RemoteSharePreflightMixin,
        _RemoteShareDirectTransferMixin {
  @override
  Future<void> _startTransferToUserDevice(
      ShareableFile file, String targetUid, String targetDeviceId,
      {String? transferId, String? friendRequestId}) async {
    final friend = _friendsService.friends
        .firstWhereOrNull((item) => item.friendUserId == targetUid);
    final displayName = friend?.friendDisplayName.trim().isNotEmpty == true
        ? friend!.friendDisplayName
        : friend?.friendEmail ?? targetUid;
    await _sendDirectFileToTarget(
      file: file,
      targetUid: targetUid,
      targetDeviceId: targetDeviceId,
      displayName: displayName,
      telemetryType: 'remote_friend_direct_send',
      preference: DirectTransferPreference.auto,
      transferId: transferId,
      friendRequestId: friendRequestId,
    );
  }
}

mixin _RemoteShareFriendSendFailureMixin
    on _RemoteShareStateMixin, _RemoteShareFriendSendActionsMixin {
  void _failRemoteFriendTransfer({
    required ShareableFile file,
    required String targetUid,
    required String transferId,
    required String status,
    required String detail,
    required String telemetryEnd,
    String retryLabel = 'Retry',
    Map<String, Object?>? telemetryData,
    String? toastTitle,
    String? toastDetail,
    bool infoToast = false,
  }) {
    _updateTransfer(transferId,
        status: status, detail: detail, phase: TransferUiPhase.failed);
    _updateRemoteRecovery([transferId], status: status, detail: detail);
    _scheduleRemoteFriendRetry(
      file: file,
      targetUid: targetUid,
      transferId: transferId,
      label: retryLabel,
    );
    if (toastTitle != null) {
      infoToast
          ? AppToast.info(toastTitle, detail: toastDetail)
          : AppToast.error(toastTitle, detail: toastDetail);
    }
    _telemetry.end(transferId, telemetryEnd, data: telemetryData ?? const {});
  }
}

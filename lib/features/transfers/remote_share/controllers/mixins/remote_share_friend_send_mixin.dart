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
    final targetLabel = _friendSendLabel(targetUid);
    final effectiveTransferId = _beginFriendSend(
      file,
      targetUid,
      targetLabel,
      transferId ?? DateTime.now().millisecondsSinceEpoch.toString(),
    );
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
      final progressNodeFuture = _beginFriendRequest(
        file,
        targetUid,
        targetLabel,
        effectiveTransferId,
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
      Zap.dialog(const Center(child: AppProgressIndicator()),
          barrierDismissible: false);
      _FriendRequestWait(
        this,
        file: file,
        targetUid: targetUid,
        transferId: effectiveTransferId,
        requestId: dispatch.requestId,
        progressNodeFuture: progressNodeFuture,
      ).start();
    } catch (e) {
      _failFriendRequestSend(file, targetUid, effectiveTransferId, e);
    }
  }

  Future<void> _beginFriendRequest(
    ShareableFile file,
    String targetUid,
    String targetLabel,
    String transferId,
  ) {
    _updateTransfer(
      transferId,
      status: 'Creating request…',
      targetLabel: targetLabel,
      batchIndex: 1,
      batchCount: 1,
      phase: TransferUiPhase.waiting,
    );
    final progressNodeFuture = _progressService.createProgressNode(
      transferId: transferId,
      recipientUid: targetUid,
      fileName: file.name,
      fileSize: file.size,
    );
    _watchTransferRuntime(
      transferId: transferId,
      senderUid: _authService.currentUser?.uid ?? '',
    );
    return progressNodeFuture;
  }

  String _friendSendLabel(String targetUid) {
    final friend = _friendsService.friends
        .firstWhereOrNull((item) => item.friendUserId == targetUid);
    return friend?.friendDisplayName.trim().isNotEmpty == true
        ? friend!.friendDisplayName
        : friend?.friendEmail ?? targetUid;
  }

  /// Registers the outgoing transfer as preparing and returns its id.
  String _beginFriendSend(
    ShareableFile file,
    String targetUid,
    String targetLabel,
    String effectiveTransferId,
  ) {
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
    return effectiveTransferId;
  }

  void _failFriendRequestSend(
    ShareableFile file,
    String targetUid,
    String transferId,
    Object error,
  ) {
    if (Zap.isDialogOpen ?? false) Zap.back();
    if (error is ZapCallableException) {
      if (error.code == 'resource-exhausted') {
        _applyRateLimitToTransfer(transferId, targetUid, serverTriggered: true);
        return;
      }
      _failRemoteFriendTransfer(
        file: file,
        targetUid: targetUid,
        transferId: transferId,
        status: 'Failed (request)',
        detail: error.message,
        telemetryEnd: 'failed',
        telemetryData: {'code': error.code, 'message': error.message},
        toastTitle: 'Failed to send request',
        toastDetail: error.toString(),
      );
      return;
    }
    _failRemoteFriendTransfer(
      file: file,
      targetUid: targetUid,
      transferId: transferId,
      status: 'Failed (request)',
      detail: error.toString(),
      telemetryEnd: 'failed',
      telemetryData: {'error': error.toString()},
      toastTitle: 'Failed to send request',
      toastDetail: error.toString(),
    );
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

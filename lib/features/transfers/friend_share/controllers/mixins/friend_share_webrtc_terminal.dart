part of '../friend_share_workflow.dart';

extension FriendShareWebRtcTerminal on FriendShareWorkflow {
  String? _firstDownloadInProgress() {
    for (final entry in _transfers.entries) {
      final t = entry.value;
      if (t.isDownload &&
          !t.phase.isTerminal &&
          !TransferStringUtils.isTerminalStatus(t.status)) {
        return entry.key;
      }
    }
    return null;
  }

  void _handleTransferFinalized(WebRTCTransferFinalization finalization) {
    final activeId = _transfers.containsKey(finalization.transferId)
        ? finalization.transferId
        : _firstDownloadInProgress();
    if (activeId == null) {
      if (finalization.isCompleted &&
          finalization.path != null &&
          finalization.transferId.startsWith('fs_')) {
        AppToast.success(
          'File received',
          detail: TransferStringUtils.friendlyPath(finalization.path!),
        );
      }
      return;
    }
    final runtimeOwner = _transferRuntimeOwners[activeId] ??
        _transferRuntimeOwners[finalization.transferId];
    _transferSessionIds.remove(activeId);
    final transfer = _transfers[activeId];
    if (finalization.isCancelled) {
      if (runtimeOwner != null) {
        unawaited(_progressService.markReceiverCancelled(
          senderUid: runtimeOwner,
          transferId: activeId,
          actor: finalization.actor ?? 'receiver',
        ));
      }
      _setActions(activeId);
      _update(
        activeId,
        status: 'Cancelled',
        progress: 0.0,
        detail: finalization.detail,
        etaRemaining: Duration.zero,
        phase: TransferUiPhase.cancelled,
      );
      if (transfer != null && Zap.isRegistered<NotificationService>()) {
        Zap.find<NotificationService>().cancelledTransferNotification(
          transferId: activeId,
          fileName: transfer.fileName,
          isDownload: transfer.isDownload,
          detail: finalization.detail,
        );
      }
      _scheduleCleanup(activeId);
      _telemetry.end(activeId, 'cancelled', data: {
        if (finalization.actor != null) 'actor': finalization.actor,
        if (finalization.reason != null) 'reason': finalization.reason,
      });
      _releaseTransferSlotIfIdle(reason: 'friend_transfer_cancelled');
      AppToast.info('Transfer cancelled', detail: finalization.detail);
      return;
    }
    if (finalization.isCompleted) {
      if (runtimeOwner != null) {
        unawaited(_progressService.markReceiverCompleted(
          senderUid: runtimeOwner,
          transferId: activeId,
        ));
      }
      final savedPath = finalization.path;
      if (savedPath != null) {
        _setActions(
          activeId,
          primaryLabel: 'Open',
          primaryAction: () {
            unawaited(HistoryFileActionsService().openPath(savedPath));
          },
          secondaryLabel: 'Show in folder',
          secondaryAction: () {
            unawaited(HistoryFileActionsService().revealPath(savedPath));
          },
        );
      } else {
        _setActions(activeId);
      }
      _update(
        activeId,
        status: 'Completed',
        progress: 1.0,
        etaRemaining: Duration.zero,
        phase: TransferUiPhase.completed,
      );
      if (transfer != null && Zap.isRegistered<NotificationService>()) {
        Zap.find<NotificationService>().completeTransferNotification(
          transferId: activeId,
          fileName: transfer.fileName,
          isDownload: true,
          detail: finalization.path == null
              ? null
              : TransferStringUtils.friendlyPath(finalization.path!),
        );
      }
      _scheduleCleanup(activeId);
      _telemetry.end(activeId, 'completed');
      _releaseTransferSlotIfIdle(reason: 'friend_receive_file_saved');
      if (savedPath != null) {
        AppToast.success(
          'File received',
          detail: TransferStringUtils.friendlyPath(savedPath),
        );
      }
      return;
    }

    final status = finalization.isSkipped
        ? 'Skipped existing file'
        : 'Failed to save file';
    _update(
      activeId,
      status: status,
      progress: 1.0,
      detail: finalization.detail,
      etaRemaining: Duration.zero,
      phase: finalization.isSkipped
          ? TransferUiPhase.completed
          : TransferUiPhase.failed,
    );
    _setActions(activeId);
    if (runtimeOwner != null) {
      if (finalization.isSkipped) {
        unawaited(_progressService.markReceiverSkipped(
          senderUid: runtimeOwner,
          transferId: activeId,
          detail: finalization.detail,
        ));
      } else {
        unawaited(_progressService.markReceiverFailed(
          senderUid: runtimeOwner,
          transferId: activeId,
          reason: finalization.detail ?? status,
        ));
      }
    }
    if (Zap.isRegistered<NotificationService>()) {
      if (finalization.isSkipped) {
        Zap.find<NotificationService>().skipTransferNotification(
          transferId: activeId,
          fileName: transfer?.fileName ?? 'Transfer',
          isDownload: true,
          detail: finalization.detail ??
              (finalization.path == null
                  ? null
                  : TransferStringUtils.friendlyPath(finalization.path!)),
        );
      } else {
        Zap.find<NotificationService>().failTransferNotification(
          transferId: activeId,
          fileName: transfer?.fileName ?? 'Transfer',
          isDownload: true,
          status: 'Could not save on this device',
          detail: finalization.detail,
        );
      }
    }
    _scheduleCleanup(activeId);
    _telemetry.end(
      activeId,
      finalization.isSkipped ? 'skipped' : 'failed',
      data: {
        if (finalization.detail != null) 'detail': finalization.detail,
      },
    );
    _releaseTransferSlotIfIdle(reason: 'friend_receive_file_terminal');
    if (finalization.isSkipped) {
      AppToast.info(status,
          detail: finalization.detail ??
              (finalization.path == null
                  ? null
                  : TransferStringUtils.friendlyPath(finalization.path!)));
    } else {
      AppToast.error(status, detail: finalization.detail);
    }
  }
}

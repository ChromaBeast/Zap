part of '../friend_share_workflow.dart';

extension FriendShareWebRtcTerminal on FriendShareWorkflow {
  /// The row an event is about: by transfer id, or by the session that
  /// carries it. An id nobody knows belongs to no row; guessing would let one
  /// peer end another peer's transfer.
  String? _rowFor(String transferId) => _transfers.containsKey(transferId)
      ? transferId
      : _transferSessionIds.keys.firstWhereOrNull((id) =>
          _transferSessionIds[id] == transferId && _transfers.containsKey(id));

  void _handleTransferFinalized(WebRTCTransferFinalization finalization) {
    final activeId = _rowFor(finalization.transferId);
    if (activeId == null) {
      if (finalization.isCompleted &&
          finalization.path != null &&
          finalization.transferId.startsWith('fs_')) {
        AppToast.success(
          AppCopy.text('uib6e11c0e'),
          detail: TransferStringUtils.friendlyPath(finalization.path!),
        );
      }
      return;
    }
    final runtimeOwner = _transferRuntimeOwners[activeId] ??
        _transferRuntimeOwners[finalization.transferId];
    _transferSessionIds.remove(activeId);
    final transfer = _transfers[activeId];
    void recordProgress() => WebRtcTerminalEffects.recordProgress(
          service: _progressService,
          runtimeOwner: runtimeOwner,
          transferId: activeId,
          finalization: finalization,
          defaultCancelActor: 'receiver',
        );
    final cancelled = finalization.isCancelled;
    final completed = finalization.isCompleted;
    final skipped = finalization.isSkipped;
    final status = cancelled
        ? 'Cancelled'
        : completed
            ? 'Completed'
            : skipped
                ? 'Skipped existing file'
                : 'Failed to save file';
    if (cancelled || completed) recordProgress();
    _setFinalizedActions(activeId, finalization);
    _update(
      activeId,
      status: status,
      progress: cancelled ? 0.0 : 1.0,
      detail: completed ? null : finalization.detail,
      etaRemaining: Duration.zero,
      phase: cancelled
          ? TransferUiPhase.cancelled
          : (completed || skipped)
              ? TransferUiPhase.completed
              : TransferUiPhase.failed,
    );
    if (!cancelled && !completed) {
      _setActions(activeId);
      recordProgress();
    }
    if ((!cancelled && !completed || transfer != null) &&
        Zap.isRegistered<NotificationService>()) {
      WebRtcTerminalEffects.notify(
        service: Zap.find<NotificationService>(),
        transferId: activeId,
        fileName: transfer?.fileName ?? 'Transfer',
        isDownload: cancelled ? transfer!.isDownload : true,
        finalization: finalization,
      );
    }
    _scheduleCleanup(activeId);
    _endFinalizedTelemetry(activeId, finalization);
    _releaseTransferSlotIfIdle(
      reason: cancelled
          ? 'friend_transfer_cancelled'
          : completed
              ? 'friend_receive_file_saved'
              : 'friend_receive_file_terminal',
    );
    _toastFinalized(finalization, status: status);
  }

  void _setFinalizedActions(
    String activeId,
    WebRTCTransferFinalization finalization,
  ) {
    final cancelled = finalization.isCancelled;
    final completed = finalization.isCompleted;
    final savedPath = finalization.path;
    if (completed && savedPath != null) {
      _setActions(
        activeId,
        primaryLabel: AppCopy.text('ui538b10e9'),
        primaryAction: () {
          unawaited(HistoryFileActionsService().openPath(savedPath));
        },
        secondaryLabel: AppCopy.text('ui63890d31'),
        secondaryAction: () {
          unawaited(HistoryFileActionsService().revealPath(savedPath));
        },
      );
    } else if (cancelled || completed) {
      _setActions(activeId);
    }
  }

  void _endFinalizedTelemetry(
    String activeId,
    WebRTCTransferFinalization finalization,
  ) {
    if (finalization.isCancelled) {
      _telemetry.end(activeId, 'cancelled', data: {
        if (finalization.actor != null) 'actor': finalization.actor,
        if (finalization.reason != null) 'reason': finalization.reason,
      });
    } else if (finalization.isCompleted) {
      _telemetry.end(activeId, 'completed');
    } else {
      _telemetry
          .end(activeId, finalization.isSkipped ? 'skipped' : 'failed', data: {
        if (finalization.detail != null) 'detail': finalization.detail,
      });
    }
  }

  void _toastFinalized(
    WebRTCTransferFinalization finalization, {
    required String status,
  }) {
    final cancelled = finalization.isCancelled;
    final completed = finalization.isCompleted;
    final skipped = finalization.isSkipped;
    final savedPath = finalization.path;
    if (cancelled) {
      AppToast.info(AppCopy.text('ui35eb80b5'), detail: finalization.detail);
    } else if (completed && savedPath != null) {
      AppToast.success(AppCopy.text('uib6e11c0e'),
          detail: TransferStringUtils.friendlyPath(savedPath));
    } else if (skipped) {
      AppToast.info(status,
          detail: finalization.detail ??
              (savedPath == null
                  ? null
                  : TransferStringUtils.friendlyPath(savedPath)));
    } else if (!completed) {
      AppToast.error(status, detail: finalization.detail);
    }
  }
}

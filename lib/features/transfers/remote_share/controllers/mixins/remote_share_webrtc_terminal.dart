part of '../remote_share_workflow.dart';

extension _RemoteShareWebRtcTerminal on _RemoteShareWebRTCMixin {
  /// The card an event is about: by transfer id, or by the session that
  /// carries it. An id nobody knows belongs to no card; guessing would let one
  /// peer change another peer's transfer.
  String? _cardFor(String transferId) {
    bool shown(String id) => _activeRemoteTransfers.any((t) => t.id == id);
    if (shown(transferId)) return transferId;
    return _transferSessionIds.keys.firstWhereOrNull(
        (id) => _transferSessionIds[id] == transferId && shown(id));
  }

  void _handleTransferFinalizedInternal(
      WebRTCTransferFinalization finalization) {
    final id = _cardFor(finalization.transferId);
    if (id == null) {
      if (finalization.isCompleted &&
          finalization.path != null &&
          !finalization.transferId.startsWith('fs_')) {
        AppToast.success(
          AppCopy.text('uib6e11c0e'),
          detail: TransferStringUtils.friendlyPath(finalization.path!),
        );
      }
      return;
    }
    _transferSessionIds.remove(id);
    final idx = _activeRemoteTransfers.indexWhere((t) => t.id == id);
    final transfer = idx == -1 ? null : _activeRemoteTransfers[idx];
    final isDownload = transfer?.isDownload ?? true;
    WebRtcTerminalEffects.recordProgress(
      service: _progressService,
      runtimeOwner: _transferRuntimeOwners[id],
      transferId: id,
      finalization: finalization,
      defaultCancelActor: isDownload ? 'receiver' : 'sender',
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
    _setFinalizedActions(id, finalization, isDownload: isDownload);
    _updateTransfer(
      id,
      status: status,
      progress: cancelled ? 0.0 : 1.0,
      detail: completed ? null : finalization.detail,
      phase: cancelled
          ? TransferUiPhase.cancelled
          : (completed || skipped)
              ? TransferUiPhase.completed
              : TransferUiPhase.failed,
    );
    if (!cancelled && !completed) _setTransferActions(id);
    if (cancelled && !isDownload) _clearRemoteRecovery([id]);
    if ((!completed || transfer != null) &&
        Zap.isRegistered<NotificationService>()) {
      WebRtcTerminalEffects.notify(
        service: Zap.find<NotificationService>(),
        transferId: id,
        fileName: transfer?.fileName ?? 'Transfer',
        isDownload: isDownload,
        finalization: finalization,
      );
    }
    if (completed && !isDownload) _clearRemoteRecovery([id]);
    _scheduleTransferCleanup(id);
    _endFinalizedTelemetry(id, finalization);
    if (_currentTransferId == id) _currentTransferId = null;
    _toastFinalized(finalization, status: status, isDownload: isDownload);
  }

  void _setFinalizedActions(
    String id,
    WebRTCTransferFinalization finalization, {
    required bool isDownload,
  }) {
    final cancelled = finalization.isCancelled;
    final completed = finalization.isCompleted;
    final savedPath = finalization.path;
    if (completed && isDownload && savedPath != null) {
      _setTransferActions(
        id,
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
      _setTransferActions(id);
    }
  }

  void _endFinalizedTelemetry(
    String id,
    WebRTCTransferFinalization finalization,
  ) {
    if (finalization.isCancelled) {
      _telemetry.end(id, 'cancelled', data: {
        if (finalization.actor != null) 'actor': finalization.actor,
        if (finalization.reason != null) 'reason': finalization.reason,
      });
    } else if (finalization.isCompleted) {
      _telemetry.end(id, 'completed');
    } else {
      _telemetry.end(id, finalization.isSkipped ? 'skipped' : 'failed', data: {
        if (finalization.detail != null) 'detail': finalization.detail,
      });
    }
  }

  void _toastFinalized(
    WebRTCTransferFinalization finalization, {
    required String status,
    required bool isDownload,
  }) {
    final cancelled = finalization.isCancelled;
    final completed = finalization.isCompleted;
    final skipped = finalization.isSkipped;
    final savedPath = finalization.path;
    if (cancelled) {
      AppToast.info(AppCopy.text('ui35eb80b5'), detail: finalization.detail);
    } else if (completed && isDownload && savedPath != null) {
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

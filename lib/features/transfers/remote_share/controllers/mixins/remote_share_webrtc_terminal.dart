part of '../remote_share_workflow.dart';

extension _RemoteShareWebRtcTerminal on _RemoteShareWebRTCMixin {
  void _handleTransferFinalizedInternal(WebRTCTransferFinalization finalization) {
    final id =
        _activeRemoteTransfers.any((t) => t.id == finalization.transferId)
            ? finalization.transferId
            : (_currentTransferId ?? _firstActiveDownloadId());
    if (id == null) {
      if (finalization.isCompleted &&
          finalization.path != null &&
          !finalization.transferId.startsWith('fs_')) {
        AppToast.success(
          'File received',
          detail: TransferStringUtils.friendlyPath(finalization.path!),
        );
      }
      return;
    }
    _transferSessionIds.remove(id);
    final idx = _activeRemoteTransfers.indexWhere((t) => t.id == id);
    final transfer = idx == -1 ? null : _activeRemoteTransfers[idx];
    final isDownload = transfer?.isDownload ?? true;
    if (finalization.isCancelled) {
      final runtimeOwner = _transferRuntimeOwners[id];
      if (runtimeOwner != null) {
        unawaited(_progressService.markReceiverCancelled(
          senderUid: runtimeOwner,
          transferId: id,
          actor: finalization.actor ?? (isDownload ? 'receiver' : 'sender'),
        ));
      }
      _setTransferActions(id);
      _updateTransfer(
        id,
        status: 'Cancelled',
        progress: 0.0,
        detail: finalization.detail,
        phase: TransferUiPhase.cancelled,
      );
      if (!isDownload) {
        _clearRemoteRecovery([id]);
      }
      if (Zap.isRegistered<NotificationService>()) {
        Zap.find<NotificationService>().cancelledTransferNotification(
          transferId: id,
          fileName: transfer?.fileName ?? 'Transfer',
          isDownload: isDownload,
          detail: finalization.detail,
        );
      }
      _scheduleTransferCleanup(id);
      _telemetry.end(id, 'cancelled', data: {
        if (finalization.actor != null) 'actor': finalization.actor,
        if (finalization.reason != null) 'reason': finalization.reason,
      });
      if (_currentTransferId == id) _currentTransferId = null;
      AppToast.info('Transfer cancelled', detail: finalization.detail);
      return;
    }
    if (finalization.isCompleted) {
      final runtimeOwner = _transferRuntimeOwners[id];
      if (runtimeOwner != null) {
        unawaited(_progressService.markReceiverCompleted(
          senderUid: runtimeOwner,
          transferId: id,
        ));
      }
      final savedPath = finalization.path;
      if (isDownload && savedPath != null) {
        _setTransferActions(
          id,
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
        _setTransferActions(id);
      }
      _updateTransfer(
        id,
        status: 'Completed',
        progress: 1.0,
        phase: TransferUiPhase.completed,
      );
      if (transfer != null && Zap.isRegistered<NotificationService>()) {
        Zap.find<NotificationService>().completeTransferNotification(
          transferId: id,
          fileName: transfer.fileName,
          isDownload: isDownload,
          detail: isDownload && finalization.path != null
              ? TransferStringUtils.friendlyPath(finalization.path!)
              : null,
        );
      }
      if (!isDownload) {
        _clearRemoteRecovery([id]);
      }
      _scheduleTransferCleanup(id);
      _telemetry.end(id, 'completed');
      if (_currentTransferId == id) _currentTransferId = null;
      if (isDownload && savedPath != null) {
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
    final runtimeOwner = _transferRuntimeOwners[id];
    if (runtimeOwner != null) {
      if (finalization.isSkipped) {
        unawaited(_progressService.markReceiverSkipped(
          senderUid: runtimeOwner,
          transferId: id,
          detail: finalization.detail,
        ));
      } else {
        unawaited(_progressService.markReceiverFailed(
          senderUid: runtimeOwner,
          transferId: id,
          reason: finalization.detail ?? status,
        ));
      }
    }
    _updateTransfer(
      id,
      status: status,
      progress: 1.0,
      detail: finalization.detail,
      phase: finalization.isSkipped
          ? TransferUiPhase.completed
          : TransferUiPhase.failed,
    );
    _setTransferActions(id);
    if (Zap.isRegistered<NotificationService>()) {
      if (finalization.isSkipped) {
        Zap.find<NotificationService>().skipTransferNotification(
          transferId: id,
          fileName: transfer?.fileName ?? 'Transfer',
          isDownload: isDownload,
          detail: finalization.detail ??
              (finalization.path == null
                  ? null
                  : TransferStringUtils.friendlyPath(finalization.path!)),
        );
      } else {
        Zap.find<NotificationService>().failTransferNotification(
          transferId: id,
          fileName: transfer?.fileName ?? 'Transfer',
          isDownload: isDownload,
          status: isDownload
              ? 'Could not save on this device'
              : 'Recipient could not save the file',
          detail: finalization.detail,
        );
      }
    }
    _scheduleTransferCleanup(id);
    _telemetry.end(
      id,
      finalization.isSkipped ? 'skipped' : 'failed',
      data: {
        if (finalization.detail != null) 'detail': finalization.detail,
      },
    );
    if (_currentTransferId == id) _currentTransferId = null;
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

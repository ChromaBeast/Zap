part of '../friend_share_workflow.dart';

extension FriendShareWebRtc on FriendShareWorkflow {
  void _setLiveCancelAction(String transferId) {
    final transfer = _transfers[transferId];
    if (transfer == null ||
        transfer.phase.isTerminal ||
        TransferStringUtils.isTerminalStatus(transfer.status) ||
        transfer.id.startsWith('friend_request:')) {
      _setActions(transferId);
      return;
    }
    _setActions(
      transferId,
      secondaryLabel: AppCopy.text('ui35afca3b'),
      secondaryKind: TransferActionKind.cancel,
      secondaryAction: () {
        unawaited(_showCancelTransferDialog(transferId));
      },
    );
  }

  Future<void> _showCancelTransferDialog(String transferId) async {
    final transfer = _transfers[transferId];
    if (transfer == null ||
        transfer.phase.isTerminal ||
        TransferStringUtils.isTerminalStatus(transfer.status)) {
      return;
    }
    if (BulkTransferCancel.confirmed) {
      // "Cancel all" already asked once for every row.
      unawaited(_cancelTransferFromUi(transferId));
      return;
    }
    Zap.dialog(AppConfirmDialog(
      titleText: AppCopy.text('uidf515d7'),
      contentText: AppCopy.text('uib454ab75', [(transfer.fileName).toString()]),
      secondaryLabel: AppCopy.text('ui8228f82b'),
      onSecondary: Zap.back,
      primaryLabel: AppCopy.text('ui5f355512'),
      primaryDestructive: true,
      onPrimary: () {
        Zap.back();
        unawaited(_cancelTransferFromUi(transferId));
      },
    ));
  }

  Future<void> _cancelTransferFromUi(String transferId) async {
    final transfer = _transfers[transferId];
    if (transfer == null) return;
    _setActions(transferId);
    _update(
      transferId,
      status: 'Cancelling…',
      detail: AppCopy.text('ui6d23bbbc'),
      phase: TransferUiPhase.cancelled,
    );
    try {
      if (_lanTransferIds.contains(transferId) &&
          Zap.isRegistered<LocalNearbyService>()) {
        await Zap.find<LocalNearbyService>().cancelTransfer(transferId);
        return;
      }
      final cancelled = await _webRTCManager.cancelActiveTransfer(
        transferId: transferId,
        transferSessionId: _transferSessionIds[transferId],
        actor: transfer.isDownload ? 'receiver' : 'sender',
      );
      if (cancelled == null && transfer.isDownload) {
        // The sender has not connected yet, so no session reports the end.
        _handleTransferFinalized(WebRTCTransferFinalization(
          transferId: transferId,
          status: 'cancelled',
          actor: 'receiver',
          reason: 'user_cancelled',
        ));
      }
    } catch (e) {
      _update(
        transferId,
        status: 'Cancel failed',
        detail: ErrorFeedbackMapper.toastDetail(e),
        phase: transfer.phase,
      );
      _setLiveCancelAction(transferId);
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui57610f00'),
        fallbackDetail: AppCopy.text('ui743c7de0'),
      );
    }
  }

  void _handleTransferProgress(String transferId, double progress) {
    final t = _transfers[transferId];
    // The sender can emit one more progress event after a cancel lands
    // (between its last cancel check and channel.send returning); it must
    // not revive the row or re-post an ongoing notification.
    if (t == null || t.phase.isTerminal) return;
    _update(
      transferId,
      progress: progress,
      transferredBytes:
          t.totalBytes == null ? null : (progress * t.totalBytes!).round(),
      status: progress >= 1.0 ? 'Finalizing…' : 'Transferring…',
      etaRemaining: progress >= 1.0
          ? Duration.zero
          : _etaRemainingForProgress(transferId, progress),
      phase: progress >= 1.0
          ? TransferUiPhase.verifying
          : TransferUiPhase.transferring,
    );
    _setLiveCancelAction(transferId);
    final runtimeOwner = _transferRuntimeOwners[transferId];
    if (runtimeOwner != null && t.isDownload) {
      unawaited(_progressService.markReceiverReceiving(
        senderUid: runtimeOwner,
        transferId: transferId,
      ));
      if (progress >= 1.0) {
        unawaited(_progressService.markReceiverFinalizing(
          senderUid: runtimeOwner,
          transferId: transferId,
        ));
      }
    } else if (!t.isDownload) {
      unawaited(_progressService.updateProgress(transferId, progress));
    }
    if (Zap.isRegistered<NotificationService>()) {
      Zap.find<NotificationService>().updateTransferProgressNotification(
        transferId: transferId,
        fileName: t.fileName,
        isDownload: t.isDownload,
        progress: progress >= 1.0 ? 0.99 : progress,
        status: progress >= 1.0 ? 'Finalizing…' : 'Transferring…',
        stage: progress >= 1.0
            ? TransferNotificationStage.finalizing
            : TransferNotificationStage.transferring,
      );
    }
  }

  void _bindWebRTCCallbacks() {
    _progressListener = (transferId, progress) {
      _handleTransferProgress(transferId, progress);
    };
    _webRTCManager.addProgressListener(_progressListener!);

    _resumeListener = (transferId, receivedBytes, totalBytes) {
      if (!_transfers.containsKey(transferId) || totalBytes <= 0) return;
      final pct = ((receivedBytes / totalBytes) * 100).clamp(0, 100);
      _update(
        transferId,
        status: 'Resuming… ${pct.toStringAsFixed(0)}%',
        phase: TransferUiPhase.transferring,
      );
      _setLiveCancelAction(transferId);
      _telemetry.event(transferId, 'resume', data: {
        'receivedBytes': receivedBytes,
        'totalBytes': totalBytes,
      });
    };
    _webRTCManager.addResumeListener(_resumeListener!);

    _senderResumeListener = (transferId, offset, totalBytes) {
      if (totalBytes <= 0) return;
      final pct = ((offset / totalBytes) * 100).clamp(0, 100);
      _update(
        transferId,
        status: 'Resuming… ${pct.toStringAsFixed(0)}%',
        phase: TransferUiPhase.transferring,
      );
      _setLiveCancelAction(transferId);
      _telemetry.event(transferId, 'resume_sender', data: {
        'offsetBytes': offset,
        'totalBytes': totalBytes,
      });
    };
    _webRTCManager.addSenderResumeListener(_senderResumeListener!);

    _transferFinalizedListener = (finalization) {
      _handleTransferFinalized(finalization);
    };
    _webRTCManager.addTransferFinalizedListener(_transferFinalizedListener!);
  }

  @visibleForTesting
  void debugTriggerFileReceived(String transferId, String path) {
    _handleTransferFinalized(WebRTCTransferFinalization(
      transferId: transferId,
      status: 'completed',
      path: path,
    ));
  }
}

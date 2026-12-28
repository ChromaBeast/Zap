part of '../local_share_workflow.dart';

mixin _LocalShareWebRTCMixin
    on _LocalShareStateMixin, _LocalShareReceiverMixin {
  void Function(String transferId, double progress)? _progressListener;
  void Function(String transferId, int receivedBytes, int totalBytes)?
      _resumeListener;
  void Function(String transferId, int offset, int totalBytes)?
      _senderResumeListener;
  void Function(WebRTCTransferFinalization finalization)?
      _transferFinalizedListener;
  bool Function(IncomingTransferRequest request)? _incomingRequestHandler;

  @override
  void _setLiveCancelAction(String transferId) {
    final transfer = _transfers[transferId];
    if (transfer == null ||
        transfer.phase.isTerminal ||
        TransferStringUtils.isTerminalStatus(transfer.status)) {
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
    Zap.dialog(
      AppConfirmDialog(
        titleText: AppCopy.text('uidf515d7'),
        contentText:
            AppCopy.text('uib454ab75', [(transfer.fileName).toString()]),
        secondaryLabel: AppCopy.text('ui8228f82b'),
        onSecondary: Zap.back,
        primaryLabel: AppCopy.text('ui5f355512'),
        primaryDestructive: true,
        onPrimary: () {
          Zap.back();
          unawaited(_cancelTransferFromUi(transferId));
        },
      ),
    );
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
      await _webRTCManager.cancelActiveTransfer(
        transferId: transferId,
        transferSessionId: _transferSessionIds[transferId],
        actor: transfer.isDownload ? 'receiver' : 'sender',
      );
    } catch (e) {
      _update(
        transferId,
        status: 'Cancel failed',
        detail: e.toString(),
        phase: transfer.phase,
      );
      _setLiveCancelAction(transferId);
      AppToast.error(AppCopy.text('ui57610f00'),
          detail: ErrorFeedbackMapper.toastDetail(e));
    }
  }

  void _bindWebRTCCallbacks() {
    _progressListener = _onWebRtcProgress;
    _webRTCManager.addProgressListener(_progressListener!);

    _transferFinalizedListener = _onWebRtcTransferFinalized;
    _webRTCManager.addTransferFinalizedListener(_transferFinalizedListener!);

    _resumeListener = (transferId, receivedBytes, totalBytes) =>
        _showResuming(transferId, receivedBytes, totalBytes);
    _webRTCManager.addResumeListener(_resumeListener!);

    _senderResumeListener = (transferId, offset, totalBytes) =>
        _showResuming(transferId, offset, totalBytes);
    _webRTCManager.addSenderResumeListener(_senderResumeListener!);

    _incomingRequestHandler = _onIncomingFileRequest;
    _webRTCManager.addIncomingFileRequestHandler(_incomingRequestHandler!);
  }

  void _onWebRtcProgress(String transferId, double progress) {
    final transfer = _transfers[transferId];
    // The sender can emit one more progress event after a cancel lands
    // (between its last cancel check and channel.send returning); it must
    // not revive the row or re-post an ongoing notification.
    if (transfer == null || transfer.phase.isTerminal) return;
    final isTerminalProgress = progress >= 1.0;
    final displayProgress = isTerminalProgress ? 0.99 : progress;
    _update(
      transferId,
      progress: displayProgress,
      etaRemaining: isTerminalProgress
          ? null
          : _etaRemainingForProgress(transferId, displayProgress),
      status: isTerminalProgress
          ? (transfer.isDownload ? 'Finalizing…' : 'Waiting for receiver…')
          : null,
      phase: isTerminalProgress
          ? TransferUiPhase.verifying
          : TransferUiPhase.transferring,
    );
    _setLiveCancelAction(transferId);
    if (Zap.isRegistered<NotificationService>()) {
      Zap.find<NotificationService>().updateTransferProgressNotification(
        transferId: transferId,
        fileName: transfer.fileName,
        isDownload: transfer.isDownload,
        progress: displayProgress,
        status: isTerminalProgress
            ? (transfer.isDownload ? 'Finalizing…' : 'Waiting for receiver…')
            : (transfer.isDownload
                ? 'Receiving on this device…'
                : 'Sending to recipient…'),
        stage: isTerminalProgress
            ? TransferNotificationStage.finalizing
            : TransferNotificationStage.transferring,
      );
    }
  }

  void _onWebRtcTransferFinalized(WebRTCTransferFinalization finalization) {
    final activeId = _transfers.containsKey(finalization.transferId)
        ? finalization.transferId
        : _activeTransferId();
    if (activeId == null) return;
    final transfer = _transfers[activeId];
    _transferSessionIds.remove(activeId);
    _setActions(activeId);
    if (finalization.isCancelled) {
      _showFinalizedCancelled(activeId, transfer, finalization);
    } else if (finalization.isCompleted) {
      _showFinalizedCompleted(activeId, transfer, finalization);
    } else {
      _showFinalizedRejected(activeId, transfer, finalization);
    }
    final hasActive = _transfers.values.any((t) =>
        t.id != activeId &&
        !t.phase.isTerminal &&
        !TransferStringUtils.isTerminalStatus(t.status));
    if (!hasActive) {
      unawaited(ForegroundServiceManager.stop());
    }
    _scheduleCleanup(activeId);
  }

  void _showFinalizedCancelled(
    String activeId,
    ActiveTransfer? transfer,
    WebRTCTransferFinalization finalization,
  ) {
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
  }

  void _showFinalizedCompleted(
    String activeId,
    ActiveTransfer? transfer,
    WebRTCTransferFinalization finalization,
  ) {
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
        isDownload: transfer.isDownload,
        detail: finalization.path == null
            ? null
            : TransferStringUtils.friendlyPath(finalization.path!),
      );
    }
  }

  /// The file was skipped or could not be saved.
  void _showFinalizedRejected(
    String activeId,
    ActiveTransfer? transfer,
    WebRTCTransferFinalization finalization,
  ) {
    _update(
      activeId,
      status: finalization.isSkipped
          ? 'Skipped existing file'
          : 'Failed to save file',
      progress: 1.0,
      detail: finalization.detail,
      etaRemaining: Duration.zero,
      phase: finalization.isSkipped
          ? TransferUiPhase.completed
          : TransferUiPhase.failed,
    );
    if (transfer == null || !Zap.isRegistered<NotificationService>()) return;
    if (finalization.isSkipped) {
      Zap.find<NotificationService>().skipTransferNotification(
        transferId: activeId,
        fileName: transfer.fileName,
        isDownload: transfer.isDownload,
        detail: finalization.detail,
      );
    } else {
      Zap.find<NotificationService>().failTransferNotification(
        transferId: activeId,
        fileName: transfer.fileName,
        isDownload: transfer.isDownload,
        status: transfer.isDownload
            ? 'Could not save on this device'
            : 'Recipient could not save the file',
        detail: finalization.detail,
      );
    }
  }

  void _showResuming(String transferId, int doneBytes, int totalBytes) {
    if (totalBytes <= 0) return;
    final pct = ((doneBytes / totalBytes) * 100).clamp(0, 100);
    _update(
      transferId,
      status: 'Resuming… ${pct.toStringAsFixed(0)}%',
      phase: TransferUiPhase.transferring,
    );
    _setLiveCancelAction(transferId);
  }

  bool _onIncomingFileRequest(IncomingTransferRequest request) {
    final myUid = _authService.currentUser?.uid;
    final isMyDevice =
        _deviceService.myDevices.any((d) => d.id == request.deviceId);
    if (myUid == null) return false;
    if (request.remoteUserId != null && request.remoteUserId != myUid) {
      return false;
    }
    if (request.remoteUserId == null && !isMyDevice) return false;

    _showAcceptDialog(
      request.fileName,
      request.deviceId,
      request.size,
      request.transferId,
      transferSessionId: request.transferSessionId,
      relativePath: request.relativePath,
    );
    return true;
  }

  void _unbindWebRTCCallbacks() {
    if (_progressListener != null) {
      _webRTCManager.removeProgressListener(_progressListener!);
    }
    if (_transferFinalizedListener != null) {
      _webRTCManager
          .removeTransferFinalizedListener(_transferFinalizedListener!);
    }
    if (_resumeListener != null) {
      _webRTCManager.removeResumeListener(_resumeListener!);
    }
    if (_senderResumeListener != null) {
      _webRTCManager.removeSenderResumeListener(_senderResumeListener!);
    }
    if (_incomingRequestHandler != null) {
      _webRTCManager.removeIncomingFileRequestHandler(_incomingRequestHandler!);
    }
  }
}

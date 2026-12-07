part of '../remote_share_workflow.dart';

mixin _RemoteShareWebRTCMixin on _RemoteShareStateMixin {
  void _initWebRTC() {
    _progressListener = (transferId, progress) {
      _handleTransferProgress(transferId, progress);
    };
    _webRTCManager.addProgressListener(_progressListener!);

    _resumeListener = (transferId, receivedBytes, totalBytes) {
      _handleResumeStatus(transferId, receivedBytes, totalBytes);
    };
    _webRTCManager.addResumeListener(_resumeListener!);

    _senderResumeListener = (transferId, offset, totalBytes) {
      final id = _activeRemoteTransfers.any((t) => t.id == transferId)
          ? transferId
          : _currentTransferId;
      if (id == null || totalBytes <= 0) return;
      final pct = ((offset / totalBytes) * 100).clamp(0, 100);
      _updateTransfer(
        id,
        status: 'Resuming… ${pct.toStringAsFixed(0)}%',
        phase: TransferUiPhase.transferring,
      );
      _setLiveCancelAction(id);
      _telemetry.event(id, 'resume_sender',
          data: {'offsetBytes': offset, 'totalBytes': totalBytes});
    };
    _webRTCManager.addSenderResumeListener(_senderResumeListener!);

    _transferFinalizedListener = (finalization) {
      _handleTransferFinalized(finalization);
    };
    _webRTCManager.addTransferFinalizedListener(_transferFinalizedListener!);

    _incomingRequestHandler = (request) {
      final myUid = _authService.currentUser?.uid;
      if (myUid == null || request.remoteUserId == null) {
        return false;
      }
      _showAcceptDialog(
        request.fileName,
        request.deviceId,
        request.size,
        request.transferId,
        remoteUserId: request.remoteUserId,
        relativePath: request.relativePath,
        sha256: request.sha256,
        transferSessionId: request.transferSessionId,
      );
      return true;
    };
    _webRTCManager.addIncomingFileRequestHandler(_incomingRequestHandler!);
  }

  void _handleTransferProgress(String transferId, double progress) {
    final id = _activeRemoteTransfers.any((t) => t.id == transferId)
        ? transferId
        : _currentTransferId;
    if (id == null) return;
    final idx = _activeRemoteTransfers.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final transfer = _activeRemoteTransfers[idx];
    // The sender can emit one more progress event after a cancel lands
    // (between its last cancel check and channel.send returning); it must
    // not revive the row or re-post an ongoing notification.
    if (transfer.phase.isTerminal) return;
    _updateTransfer(
      id,
      progress: progress,
      transferredBytes: transfer.totalBytes == null
          ? null
          : (progress * transfer.totalBytes!).round(),
      status: progress >= 1.0 ? 'Finalizing…' : 'Transferring…',
      phase: progress >= 1.0
          ? TransferUiPhase.verifying
          : TransferUiPhase.transferring,
    );
    _setLiveCancelAction(id);
    final runtimeOwner = _transferRuntimeOwners[id];
    if (!transfer.isDownload) {
      unawaited(_progressService.updateProgress(id, progress));
    } else if (runtimeOwner != null) {
      unawaited(_progressService.markReceiverReceiving(
        senderUid: runtimeOwner,
        transferId: id,
        progress: progress,
      ));
      if (progress >= 1.0) {
        unawaited(_progressService.markReceiverFinalizing(
          senderUid: runtimeOwner,
          transferId: id,
        ));
      }
    }
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final shouldNotify = progress >= 1.0 ||
        _progressService.throttleGate
            .shouldUpdateUi(id, progress, nowMs: nowMs);
    if (shouldNotify && Zap.isRegistered<NotificationService>()) {
      _progressService.throttleGate.recordUiUpdate(id, nowMs: nowMs);
      Zap.find<NotificationService>().updateTransferProgressNotification(
        transferId: id,
        fileName: transfer.fileName,
        isDownload: transfer.isDownload,
        progress: progress >= 1.0 ? 0.99 : progress,
        status: progress >= 1.0 ? 'Finalizing…' : 'Transferring…',
        stage: progress >= 1.0
            ? TransferNotificationStage.finalizing
            : TransferNotificationStage.transferring,
      );
    }
  }

  void _disposeWebRTC() {
    if (_progressListener != null) {
      _webRTCManager.removeProgressListener(_progressListener!);
    }
    if (_resumeListener != null) {
      _webRTCManager.removeResumeListener(_resumeListener!);
    }
    if (_senderResumeListener != null) {
      _webRTCManager.removeSenderResumeListener(_senderResumeListener!);
    }
    if (_fileReceivedListener != null) {
      _webRTCManager.removeFileReceivedListener(_fileReceivedListener!);
    }
    if (_transferFinalizedListener != null) {
      _webRTCManager
          .removeTransferFinalizedListener(_transferFinalizedListener!);
    }
    if (_incomingRequestHandler != null) {
      _webRTCManager.removeIncomingFileRequestHandler(_incomingRequestHandler!);
    }
  }

  void _handleResumeStatus(
      String transferId, int receivedBytes, int totalBytes) {
    final id = _activeRemoteTransfers.any((t) => t.id == transferId)
        ? transferId
        : _currentTransferId;
    if (id == null || totalBytes <= 0) return;
    final pct = ((receivedBytes / totalBytes) * 100).clamp(0, 100);
    _updateTransfer(
      id,
      status: 'Resuming… ${pct.toStringAsFixed(0)}%',
      phase: TransferUiPhase.transferring,
    );
    _setLiveCancelAction(id);
    _telemetry.event(id, 'resume',
        data: {'receivedBytes': receivedBytes, 'totalBytes': totalBytes});
  }

  @override
  void _handleTransferFinalized(WebRTCTransferFinalization finalization) {
    _handleTransferFinalizedInternal(finalization);
  }

  Future<void> _showAcceptDialog(
    String fileName,
    String senderId,
    int size,
    String transferId, {
    String? remoteUserId,
    String? relativePath,
    String? sha256,
    String? transferSessionId,
  }) {
    return _handleRemoteShareAcceptDialog(
      this,
      fileName: fileName,
      senderId: senderId,
      size: size,
      transferId: transferId,
      remoteUserId: remoteUserId,
      relativePath: relativePath,
      sha256: sha256,
      transferSessionId: transferSessionId,
    );
  }
}

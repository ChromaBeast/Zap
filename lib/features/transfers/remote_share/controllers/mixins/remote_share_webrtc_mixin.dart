part of '../remote_share_controller.dart';

Future<void> _showRemoteShareSavedDialog(String path) async {
  final friendlyPath = TransferStringUtils.friendlyPath(path);
  for (var attempt = 0; attempt < 12; attempt += 1) {
    if (!(Get.isDialogOpen ?? false)) {
      Get.dialog(
        AppConfirmDialog(
          titleText: 'File Received',
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('File saved successfully to:'),
              const SizedBox(height: 8),
              SelectableText(
                friendlyPath,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          primaryLabel: 'OK',
          primaryFilled: false,
          onPrimary: () => Get.back(),
        ),
      );
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }
  AppToast.success('File received', detail: friendlyPath);
}

mixin _RemoteShareWebRTCMixin on _RemoteShareStateMixin {
  void _initWebRTC() {
    _progressListener = (transferId, progress) {
      final id = _activeRemoteTransfers.any((t) => t.id == transferId)
          ? transferId
          : _currentTransferId;
      if (id == null) return;
      final idx = _activeRemoteTransfers.indexWhere((t) => t.id == id);
      if (idx == -1) return;
      final transfer = _activeRemoteTransfers[idx];
      final isTerminalProgress = progress >= 1.0;
      final displayProgress = isTerminalProgress ? 0.99 : progress;
      final status = isTerminalProgress
          ? (transfer.isDownload ? 'Finalizing...' : 'Waiting for receiver...')
          : 'Transferring...';
      _updateTransfer(
        id,
        progress: displayProgress,
        status: status,
        phase: isTerminalProgress
            ? TransferUiPhase.verifying
            : TransferUiPhase.transferring,
      );
      if (Get.isRegistered<NotificationService>()) {
        Get.find<NotificationService>().updateTransferProgressNotification(
          transferId: id,
          fileName: transfer.fileName,
          isDownload: transfer.isDownload,
          progress: displayProgress,
          status: status,
          stage: isTerminalProgress
              ? TransferNotificationStage.finalizing
              : TransferNotificationStage.transferring,
        );
      }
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
        status: 'Resuming... ${pct.toStringAsFixed(0)}%',
        phase: TransferUiPhase.transferring,
      );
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
      );
      return true;
    };
    _webRTCManager.addIncomingFileRequestHandler(_incomingRequestHandler!);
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
      status: 'Resuming... ${pct.toStringAsFixed(0)}%',
      phase: TransferUiPhase.transferring,
    );
    _telemetry.event(id, 'resume',
        data: {'receivedBytes': receivedBytes, 'totalBytes': totalBytes});
  }

  void _handleTransferFinalized(WebRTCTransferFinalization finalization) {
    final id =
        _activeRemoteTransfers.any((t) => t.id == finalization.transferId)
            ? finalization.transferId
            : (_currentTransferId ?? _firstActiveDownloadId());
    if (id == null) {
      if (finalization.isCompleted && finalization.path != null) {
        unawaited(_showRemoteShareSavedDialog(finalization.path!));
      }
      return;
    }
    final idx = _activeRemoteTransfers.indexWhere((t) => t.id == id);
    final transfer = idx == -1 ? null : _activeRemoteTransfers[idx];
    final isDownload = transfer?.isDownload ?? true;
    if (finalization.isCompleted) {
      _updateTransfer(
        id,
        status: 'Completed',
        progress: 1.0,
        phase: TransferUiPhase.completed,
      );
      if (transfer != null && Get.isRegistered<NotificationService>()) {
        Get.find<NotificationService>().completeTransferNotification(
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
      if (finalization.path != null) {
        unawaited(_showRemoteShareSavedDialog(finalization.path!));
      }
      return;
    }

    final status = finalization.isSkipped
        ? 'Skipped existing file'
        : 'Failed to save file';
    _updateTransfer(
      id,
      status: status,
      progress: 1.0,
      detail: finalization.detail,
      phase: finalization.isSkipped
          ? TransferUiPhase.completed
          : TransferUiPhase.failed,
    );
    if (Get.isRegistered<NotificationService>()) {
      if (finalization.isSkipped) {
        Get.find<NotificationService>().skipTransferNotification(
          transferId: id,
          fileName: transfer?.fileName ?? 'Transfer',
          isDownload: isDownload,
          detail: finalization.detail ??
              (finalization.path == null
                  ? null
                  : TransferStringUtils.friendlyPath(finalization.path!)),
        );
      } else {
        Get.find<NotificationService>().failTransferNotification(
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

  void _handleFileReceived(String transferId, String path) {
    final id = _activeRemoteTransfers.any((t) => t.id == transferId)
        ? transferId
        : (_currentTransferId ?? _firstActiveDownloadId());
    if (id != null) {
      _updateTransfer(
        id,
        status: 'Finalizing...',
        progress: 0.99,
        phase: TransferUiPhase.verifying,
      );
    }
  }

  Future<void> _showAcceptDialog(
    String fileName,
    String senderId,
    int size,
    String transferId, {
    String? remoteUserId,
    String? relativePath,
    String? sha256,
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
    );
  }
}

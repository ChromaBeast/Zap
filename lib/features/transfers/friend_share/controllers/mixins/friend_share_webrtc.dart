part of '../friend_share_controller.dart';

Future<void> _showFriendShareSavedDialog(String path) async {
  final friendlyPath = TransferStringUtils.friendlyPath(path);
  for (var attempt = 0; attempt < 12; attempt += 1) {
    if (!(Get.isDialogOpen ?? false)) {
      Get.dialog(AppConfirmDialog(
        titleText: 'File Received',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('File saved to:'),
            const SizedBox(height: 8),
            SelectableText(
              friendlyPath,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        primaryLabel: 'OK',
        primaryFilled: false,
        onPrimary: Get.back,
      ));
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }
  AppToast.success('File received', detail: friendlyPath);
}

extension FriendShareWebRtc on FriendShareController {
  void _bindWebRTCCallbacks() {
    _progressListener = (transferId, progress) {
      final t = _transfers[transferId];
      if (t == null) return;
      final isTerminalProgress = progress >= 1.0;
      final displayProgress = isTerminalProgress ? 0.99 : progress;
      _update(
        transferId,
        progress: displayProgress,
        etaRemaining: isTerminalProgress
            ? null
            : _etaRemainingForProgress(transferId, displayProgress),
        status: isTerminalProgress
            ? (t.isDownload ? 'Finalizing...' : 'Waiting for receiver...')
            : null,
        phase: isTerminalProgress
            ? TransferUiPhase.verifying
            : TransferUiPhase.transferring,
      );
      if (Get.isRegistered<NotificationService>()) {
        Get.find<NotificationService>().updateTransferProgressNotification(
          transferId: transferId,
          fileName: t.fileName,
          isDownload: t.isDownload,
          progress: displayProgress,
          status: isTerminalProgress
              ? (t.isDownload ? 'Finalizing...' : 'Waiting for receiver...')
              : (t.isDownload
                  ? 'Receiving on this device...'
                  : 'Sending to recipient...'),
          stage: isTerminalProgress
              ? TransferNotificationStage.finalizing
              : TransferNotificationStage.transferring,
        );
      }
      if (!t.isDownload) {
        // Push to RTDB so recipient sees it.
        _progressService.updateProgress(transferId, progress);
      }
    };
    _webRTCManager.addProgressListener(_progressListener!);

    _resumeListener = (transferId, receivedBytes, totalBytes) {
      if (!_transfers.containsKey(transferId) || totalBytes <= 0) return;
      final pct = ((receivedBytes / totalBytes) * 100).clamp(0, 100);
      _update(
        transferId,
        status: 'Resuming... ${pct.toStringAsFixed(0)}%',
        phase: TransferUiPhase.transferring,
      );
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
        status: 'Resuming... ${pct.toStringAsFixed(0)}%',
        phase: TransferUiPhase.transferring,
      );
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
    _progressService.cancelWatch(finalization.transferId);
    final activeId = _transfers.containsKey(finalization.transferId)
        ? finalization.transferId
        : _firstDownloadInProgress();
    if (activeId == null) {
      if (finalization.isCompleted && finalization.path != null) {
        unawaited(_showFriendShareSavedDialog(finalization.path!));
      }
      return;
    }
    final transfer = _transfers[activeId];
    if (finalization.isCompleted) {
      _update(
        activeId,
        status: 'Completed',
        progress: 1.0,
        etaRemaining: Duration.zero,
        phase: TransferUiPhase.completed,
      );
      if (transfer != null && Get.isRegistered<NotificationService>()) {
        Get.find<NotificationService>().completeTransferNotification(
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
      if (finalization.path != null) {
        unawaited(_showFriendShareSavedDialog(finalization.path!));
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
    if (Get.isRegistered<NotificationService>()) {
      if (finalization.isSkipped) {
        Get.find<NotificationService>().skipTransferNotification(
          transferId: activeId,
          fileName: transfer?.fileName ?? 'Transfer',
          isDownload: true,
          detail: finalization.detail ??
              (finalization.path == null
                  ? null
                  : TransferStringUtils.friendlyPath(finalization.path!)),
        );
      } else {
        Get.find<NotificationService>().failTransferNotification(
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

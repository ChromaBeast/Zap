part of '../friend_share_controller.dart';

extension FriendShareWebRtc on FriendShareController {
  void _bindWebRTCCallbacks() {
    _progressListener = (transferId, progress) {
      final t = _transfers[transferId];
      if (t == null) return;
      _update(
        transferId,
        progress: progress,
        etaRemaining: _etaRemainingForProgress(transferId, progress),
        phase:
            progress >= 1.0 ? TransferUiPhase.completed : TransferUiPhase.transferring,
      );
      if (Get.isRegistered<NotificationService>()) {
        Get.find<NotificationService>().updateTransferProgressNotification(
          transferId: transferId,
          fileName: t.fileName,
          isDownload: t.isDownload,
          progress: progress,
          status: t.isDownload ? 'Receiving transfer' : 'Sending transfer',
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

    _fileReceivedListener = (transferId, path) {
      final activeId = _transfers.containsKey(transferId)
          ? transferId
          : _firstDownloadInProgress();
      if (activeId != null) {
        final transfer = _transfers[activeId];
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
          );
        }
        _scheduleCleanup(activeId);
      }
      _releaseTransferSlotIfIdle(reason: 'friend_receive_file_saved');
      if (!(Get.isDialogOpen ?? false)) {
        Get.dialog(AppConfirmDialog(
          titleText: 'File Received',
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('File saved to:'),
              const SizedBox(height: 8),
              SelectableText(TransferStringUtils.friendlyPath(path),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          primaryLabel: 'OK',
          primaryFilled: false,
          onPrimary: Get.back,
        ));
      }
    };
    _webRTCManager.addFileReceivedListener(_fileReceivedListener!);
  }

  @visibleForTesting
  void debugTriggerFileReceived(String transferId, String path) {
    final activeId = _transfers.containsKey(transferId)
        ? transferId
        : _firstDownloadInProgress();
    if (activeId != null) {
      final transfer = _transfers[activeId];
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
        );
      }
      _scheduleCleanup(activeId);
    }
    _releaseTransferSlotIfIdle(reason: 'friend_receive_file_saved');
    if (!(Get.isDialogOpen ?? false)) {
      Get.dialog(AppConfirmDialog(
        titleText: 'File Received',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('File saved to:'),
            const SizedBox(height: 8),
            SelectableText(TransferStringUtils.friendlyPath(path),
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        primaryLabel: 'OK',
        primaryFilled: false,
        onPrimary: Get.back,
      ));
    }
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
}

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
      secondaryLabel: 'Cancel',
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
    Get.dialog(AppConfirmDialog(
      titleText: 'Cancel transfer?',
      contentText:
          'This will stop ${transfer.fileName} and end the current session.',
      secondaryLabel: 'Keep transfer',
      onSecondary: Get.back,
      primaryLabel: 'Cancel transfer',
      primaryDestructive: true,
      onPrimary: () {
        Get.back();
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
      status: 'Cancelling...',
      detail: 'Stopping transfer...',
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
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: 'Failed to cancel transfer',
        fallbackDetail: 'Please try again.',
      );
    }
  }

  void _bindWebRTCCallbacks() {
    _progressListener = (transferId, progress) {
      final t = _transfers[transferId];
      if (t == null) return;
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
      if (Get.isRegistered<NotificationService>()) {
        Get.find<NotificationService>().updateTransferProgressNotification(
          transferId: transferId,
          fileName: t.fileName,
          isDownload: t.isDownload,
          progress: progress >= 1.0 ? 0.99 : progress,
          status: progress >= 1.0 ? 'Finalizing...' : 'Transferring...',
          stage: progress >= 1.0
              ? TransferNotificationStage.finalizing
              : TransferNotificationStage.transferring,
        );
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
        status: 'Resuming... ${pct.toStringAsFixed(0)}%',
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
    final runtimeOwner = _transferRuntimeOwners[finalization.transferId];
    final activeId = _transfers.containsKey(finalization.transferId)
        ? finalization.transferId
        : _firstDownloadInProgress();
    if (activeId == null) {
      if (finalization.isCompleted && finalization.path != null) {
        unawaited(_showFriendShareSavedDialog(finalization.path!));
      }
      return;
    }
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
      if (transfer != null && Get.isRegistered<NotificationService>()) {
        Get.find<NotificationService>().cancelledTransferNotification(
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
      _setActions(activeId);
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

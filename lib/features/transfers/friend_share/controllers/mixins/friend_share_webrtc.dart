part of '../friend_share_workflow.dart';

Future<void> _showFriendShareSavedDialog(String path) async {
  final friendlyPath = TransferStringUtils.friendlyPath(path);
  for (var attempt = 0; attempt < 12; attempt += 1) {
    if (!(Zap.isDialogOpen ?? false)) {
      Zap.dialog(AppConfirmDialog(
        titleText: 'File received',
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
        onPrimary: Zap.back,
      ));
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }
  AppToast.success('File received', detail: friendlyPath);
}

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
    Zap.dialog(AppConfirmDialog(
      titleText: 'Cancel transfer?',
      contentText:
          'This will stop ${transfer.fileName} and end the current session.',
      secondaryLabel: 'Keep transfer',
      onSecondary: Zap.back,
      primaryLabel: 'Cancel transfer',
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
      detail: 'Stopping transfer…',
      phase: TransferUiPhase.cancelled,
    );
    try {
      if (_lanTransferIds.contains(transferId) &&
          Zap.isRegistered<LocalNearbyService>()) {
        await Zap.find<LocalNearbyService>().cancelTransfer(transferId);
        return;
      }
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

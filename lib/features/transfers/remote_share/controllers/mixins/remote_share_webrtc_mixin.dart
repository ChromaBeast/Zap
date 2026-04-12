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
  @override
  void _setLiveCancelAction(String transferId) {
    final index =
        _activeRemoteTransfers.indexWhere((item) => item.id == transferId);
    if (index == -1) return;
    final transfer = _activeRemoteTransfers[index];
    if (transfer.phase.isTerminal ||
        TransferStringUtils.isTerminalStatus(transfer.status) ||
        transfer.id.startsWith('remote_request:')) {
      _setTransferActions(transferId);
      return;
    }
    _setTransferActions(
      transferId,
      secondaryLabel: 'Cancel',
      secondaryAction: () {
        unawaited(_showCancelTransferDialog(transferId));
      },
    );
  }

  Future<void> _showCancelTransferDialog(String transferId) async {
    final transfer = _activeRemoteTransfers
        .firstWhereOrNull((item) => item.id == transferId);
    if (transfer == null ||
        transfer.phase.isTerminal ||
        TransferStringUtils.isTerminalStatus(transfer.status)) {
      return;
    }
    Get.dialog(
      AppConfirmDialog(
        titleText: 'Cancel transfer?',
        contentText:
            'This will stop ${transfer.fileName} and remove the current connection.',
        secondaryLabel: 'Keep transfer',
        onSecondary: Get.back,
        primaryLabel: 'Cancel transfer',
        primaryDestructive: true,
        onPrimary: () {
          Get.back();
          unawaited(_cancelTransferFromUi(transferId));
        },
      ),
    );
  }

  Future<void> _cancelTransferFromUi(String transferId) async {
    final transfer = _activeRemoteTransfers
        .firstWhereOrNull((item) => item.id == transferId);
    if (transfer == null) return;
    _setTransferActions(transferId);
    _updateTransfer(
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
      _updateTransfer(
        transferId,
        status: 'Cancel failed',
        detail: e.toString(),
        phase: transfer.phase,
      );
      _setLiveCancelAction(transferId);
      AppToast.error('Failed to cancel transfer', detail: e.toString());
    }
  }

  void _initWebRTC() {
    _progressListener = (transferId, progress) {
      final id = _activeRemoteTransfers.any((t) => t.id == transferId)
          ? transferId
          : _currentTransferId;
      if (id == null) return;
      final idx = _activeRemoteTransfers.indexWhere((t) => t.id == id);
      if (idx == -1) return;
      final transfer = _activeRemoteTransfers[idx];
      final runtimeOwner = _transferRuntimeOwners[id];
      if (!transfer.isDownload) {
        unawaited(_progressService.updateProgress(id, progress));
      } else if (runtimeOwner != null) {
        unawaited(_progressService.markReceiverReceiving(
          senderUid: runtimeOwner,
          transferId: id,
        ));
        if (progress >= 1.0) {
          unawaited(_progressService.markReceiverFinalizing(
            senderUid: runtimeOwner,
            transferId: id,
          ));
        }
      }
      if (Get.isRegistered<NotificationService>()) {
        Get.find<NotificationService>().updateTransferProgressNotification(
          transferId: id,
          fileName: transfer.fileName,
          isDownload: transfer.isDownload,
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
    _setLiveCancelAction(id);
    _telemetry.event(id, 'resume',
        data: {'receivedBytes': receivedBytes, 'totalBytes': totalBytes});
  }

  @override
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
      if (Get.isRegistered<NotificationService>()) {
        Get.find<NotificationService>().cancelledTransferNotification(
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
      _setTransferActions(id);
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

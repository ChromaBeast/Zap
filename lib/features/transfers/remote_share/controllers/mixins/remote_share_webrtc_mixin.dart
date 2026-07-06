part of '../remote_share_workflow.dart';

Future<void> _showRemoteShareSavedDialog(String path) async {
  final friendlyPath = TransferStringUtils.friendlyPath(path);
  for (var attempt = 0; attempt < 12; attempt += 1) {
    if (!(Zap.isDialogOpen ?? false)) {
      Zap.dialog(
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
          onPrimary: () => Zap.back(),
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
    Zap.dialog(
      AppConfirmDialog(
        titleText: 'Cancel transfer?',
        contentText:
            'This will stop ${transfer.fileName} and remove the current connection.',
        secondaryLabel: 'Keep transfer',
        onSecondary: Zap.back,
        primaryLabel: 'Cancel transfer',
        primaryDestructive: true,
        onPrimary: () {
          Zap.back();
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
          progress: progress,
        ));
        if (progress >= 1.0) {
          unawaited(_progressService.markReceiverFinalizing(
            senderUid: runtimeOwner,
            transferId: id,
          ));
        }
      }
      // Gate notification updates at UI cadence (≥100 ms) to avoid
      // per-chunk notification API calls.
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

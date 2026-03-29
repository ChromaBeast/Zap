part of '../remote_share_controller.dart';

final Expando<Set<String>> _completedRemoteShareTransfers =
    Expando<Set<String>>();

Set<String> _completedTransferIdsFor(_RemoteShareStateMixin controller) {
  return _completedRemoteShareTransfers[controller] ??= <String>{};
}

mixin _RemoteShareWebRTCMixin on _RemoteShareStateMixin {
  void _initWebRTC() {
    final completedTransferIds = _completedTransferIdsFor(this);
    _progressListener = (transferId, progress) {
      final id = _activeRemoteTransfers.any((t) => t.id == transferId)
          ? transferId
          : _currentTransferId;
      if (id == null) return;
      if (progress < 1.0) {
        completedTransferIds.remove(id);
      }
      final idx = _activeRemoteTransfers.indexWhere((t) => t.id == id);
      if (idx == -1) return;
      final transfer = _activeRemoteTransfers[idx];
      _updateTransfer(
        id,
        progress: progress,
        status: progress >= 1.0 ? 'Completed' : 'Transferring...',
        phase: progress >= 1.0
            ? TransferUiPhase.completed
            : TransferUiPhase.transferring,
      );
      if (Get.isRegistered<NotificationService>()) {
        Get.find<NotificationService>().updateTransferProgressNotification(
          transferId: id,
          fileName: transfer.fileName,
          isDownload: transfer.isDownload,
          progress: progress,
          status:
              transfer.isDownload ? 'Receiving transfer' : 'Sending transfer',
        );
      }
      if (progress >= 1.0) {
        if (!completedTransferIds.add(id)) {
          return;
        }
        if (Get.isRegistered<NotificationService>()) {
          Get.find<NotificationService>().completeTransferNotification(
            transferId: id,
            fileName: transfer.fileName,
            isDownload: transfer.isDownload,
          );
        }
        _scheduleTransferCleanup(id);
        if (_currentTransferId == id) _currentTransferId = null;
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

    _fileReceivedListener = (transferId, path) {
      _handleFileReceived(transferId, path);
    };
    _webRTCManager.addFileReceivedListener(_fileReceivedListener!);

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

  void _handleFileReceived(String transferId, String path) {
    final id = _activeRemoteTransfers.any((t) => t.id == transferId)
        ? transferId
        : (_currentTransferId ?? _firstActiveDownloadId());
    if (id != null) {
      final idx = _activeRemoteTransfers.indexWhere((t) => t.id == id);
      final transfer = idx == -1 ? null : _activeRemoteTransfers[idx];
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
          isDownload: true,
        );
      }
      _scheduleTransferCleanup(id);
      if (_currentTransferId == id) _currentTransferId = null;
    }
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
                TransferStringUtils.friendlyPath(path),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          primaryLabel: 'OK',
          primaryFilled: false,
          onPrimary: () => Get.back(),
        ),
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

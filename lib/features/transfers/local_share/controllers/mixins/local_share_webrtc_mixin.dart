part of '../local_share_controller.dart';

mixin _LocalShareWebRTCMixin
    on _LocalShareStateMixin, _LocalShareReceiverMixin {
  void Function(String transferId, double progress)? _progressListener;
  void Function(String transferId, int receivedBytes, int totalBytes)?
      _resumeListener;
  void Function(String transferId, int offset, int totalBytes)?
      _senderResumeListener;
  void Function(String transferId, String path)? _fileReceivedListener;
  bool Function(IncomingTransferRequest request)? _incomingRequestHandler;

  void _bindWebRTCCallbacks() {
    _progressListener = (transferId, progress) {
      final transfer = _transfers[transferId];
      if (transfer == null) return;
      final isTerminalProgress = progress >= 1.0;
      final displayProgress = isTerminalProgress ? 0.99 : progress;
      _update(
        transferId,
        progress: displayProgress,
        etaRemaining: isTerminalProgress
            ? null
            : _etaRemainingForProgress(transferId, displayProgress),
        status: isTerminalProgress
            ? (transfer.isDownload
                ? 'Finalizing...'
                : 'Waiting for receiver...')
            : null,
        phase: isTerminalProgress
            ? TransferUiPhase.verifying
            : TransferUiPhase.transferring,
      );
      if (Get.isRegistered<NotificationService>()) {
        Get.find<NotificationService>().updateTransferProgressNotification(
          transferId: transferId,
          fileName: transfer.fileName,
          isDownload: transfer.isDownload,
          progress: displayProgress,
          status: isTerminalProgress
              ? (transfer.isDownload
                  ? 'Finalizing...'
                  : 'Waiting for receiver...')
              : (transfer.isDownload
                  ? 'Receiving on this device...'
                  : 'Sending to recipient...'),
          stage: isTerminalProgress
              ? TransferNotificationStage.finalizing
              : TransferNotificationStage.transferring,
        );
      }
    };
    _webRTCManager.addProgressListener(_progressListener!);

    _fileReceivedListener = (transferId, path) {
      final activeId =
          _transfers.containsKey(transferId) ? transferId : _activeTransferId();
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
            detail: TransferStringUtils.friendlyPath(path),
          );
        }
        _scheduleCleanup(activeId);
      }
    };
    _webRTCManager.addFileReceivedListener(_fileReceivedListener!);

    _resumeListener = (transferId, receivedBytes, totalBytes) {
      if (totalBytes <= 0) return;
      final pct = ((receivedBytes / totalBytes) * 100).clamp(0, 100);
      _update(
        transferId,
        status: 'Resuming... ${pct.toStringAsFixed(0)}%',
        phase: TransferUiPhase.transferring,
      );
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
    };
    _webRTCManager.addSenderResumeListener(_senderResumeListener!);

    _incomingRequestHandler = (request) {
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
      );
      return true;
    };
    _webRTCManager.addIncomingFileRequestHandler(_incomingRequestHandler!);
  }

  void _unbindWebRTCCallbacks() {
    if (_progressListener != null) {
      _webRTCManager.removeProgressListener(_progressListener!);
    }
    if (_fileReceivedListener != null) {
      _webRTCManager.removeFileReceivedListener(_fileReceivedListener!);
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

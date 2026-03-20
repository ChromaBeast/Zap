part of '../remote_share_controller.dart';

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
      _activeRemoteTransfers[idx] = transfer.copyWith(
        progress: progress,
        status: progress >= 1.0 ? 'Completed' : 'Transferring...',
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
      final id = _activeRemoteTransfers.any((t) => t.id == transferId)
          ? transferId
          : _currentTransferId;
      if (id == null || totalBytes <= 0) return;
      final pct = ((receivedBytes / totalBytes) * 100).clamp(0, 100);
      _updateTransfer(id, status: 'Resuming... ${pct.toStringAsFixed(0)}%');
      _telemetry.event(id, 'resume',
          data: {'receivedBytes': receivedBytes, 'totalBytes': totalBytes});
    };
    _webRTCManager.addResumeListener(_resumeListener!);

    _senderResumeListener = (transferId, offset, totalBytes) {
      final id = _activeRemoteTransfers.any((t) => t.id == transferId)
          ? transferId
          : _currentTransferId;
      if (id == null || totalBytes <= 0) return;
      final pct = ((offset / totalBytes) * 100).clamp(0, 100);
      _updateTransfer(id, status: 'Resuming... ${pct.toStringAsFixed(0)}%');
      _telemetry.event(id, 'resume_sender',
          data: {'offsetBytes': offset, 'totalBytes': totalBytes});
    };
    _webRTCManager.addSenderResumeListener(_senderResumeListener!);

    _fileReceivedListener = (transferId, path) {
      final id = _activeRemoteTransfers.any((t) => t.id == transferId)
          ? transferId
          : (_currentTransferId ?? _firstActiveDownloadId());
      if (id != null) {
        final idx = _activeRemoteTransfers.indexWhere((t) => t.id == id);
        final transfer = idx == -1 ? null : _activeRemoteTransfers[idx];
        _updateTransfer(id, status: 'Completed', progress: 1.0);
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
                SelectableText(TransferStringUtils.friendlyPath(path),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            primaryLabel: 'OK',
            primaryFilled: false,
            onPrimary: () => Get.back(),
          ),
        );
      }
    };
    _webRTCManager.addFileReceivedListener(_fileReceivedListener!);

    _incomingRequestHandler = (request) {
      final myUid = _authService.currentUser?.uid;
      if (myUid == null) return false;
      final isMyDevice =
          _deviceService.myDevices.any((d) => d.id == request.deviceId);
      if (request.remoteUserId != null && request.remoteUserId == myUid) {
        return false;
      }
      if (request.remoteUserId == null && isMyDevice) return false;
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

  void _showAcceptDialog(
      String fileName, String senderId, int size, String transferId) {
    Get.dialog(
      TransferAcceptDialog(
        titleText: 'Incoming File Request',
        senderLabel: 'Device: $senderId',
        summaryName: fileName,
        sizeLabel: '${(size / 1024 / 1024).toStringAsFixed(2)} MB',
        onReject: () => _webRTCManager.rejectIncomingTransfer(),
        onAccept: () {
          _webRTCManager.acceptIncomingTransfer();
          AppToast.loading('Downloading $fileName...');
          final effectiveId = transferId.isNotEmpty
              ? transferId
              : DateTime.now().millisecondsSinceEpoch.toString();
          _currentTransferId = effectiveId;
          _addTransfer(ActiveTransfer(
            id: effectiveId,
            fileName: fileName,
            status: 'Downloading...',
            progress: 0.0,
            isDownload: true,
          ));
          if (Get.isRegistered<NotificationService>()) {
            Get.find<NotificationService>().showTransferStartedNotification(
              transferId: effectiveId,
              fileName: fileName,
              isDownload: true,
            );
          }
        },
      ),
      barrierDismissible: false,
    );
  }
}

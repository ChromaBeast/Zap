part of 'remote_share_controller.dart';

mixin _RemoteShareWebRTCMixin on _RemoteShareStateMixin {
  void _initWebRTC() {
    _progressListener = (transferId, progress) {
      final id = _activeRemoteTransfers.any((t) => t['id'] == transferId)
          ? transferId
          : _currentTransferId;
      if (id == null) return;
      final idx = _activeRemoteTransfers.indexWhere((t) => t['id'] == id);
      if (idx == -1) return;
      final transfer = _activeRemoteTransfers[idx];
      transfer['progress'] = progress;
      transfer['status'] = progress >= 1.0 ? 'Completed' : 'Transferring...';
      _activeRemoteTransfers.refresh();
      if (progress >= 1.0) {
        _scheduleTransferCleanup(id);
        if (_currentTransferId == id) _currentTransferId = null;
      }
    };
    _webRTCManager.addProgressListener(_progressListener!);

    _resumeListener = (transferId, receivedBytes, totalBytes) {
      final id = _activeRemoteTransfers.any((t) => t['id'] == transferId)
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
      final id = _activeRemoteTransfers.any((t) => t['id'] == transferId)
          ? transferId
          : _currentTransferId;
      if (id == null || totalBytes <= 0) return;
      final pct = ((offset / totalBytes) * 100).clamp(0, 100);
      _updateTransfer(id, status: 'Resuming... ${pct.toStringAsFixed(0)}%');
      _telemetry.event(id, 'resume_sender',
          data: {'offsetBytes': offset, 'totalBytes': totalBytes});
    };
    _webRTCManager.addSenderResumeListener(_senderResumeListener!);

    _fileReceivedListener = (path) {
      final id = _currentTransferId ?? _firstActiveDownloadId();
      if (id != null) {
        _updateTransfer(id, status: 'Completed', progress: 1.0);
        _scheduleTransferCleanup(id);
        if (_currentTransferId == id) _currentTransferId = null;
      }
      if (!(Get.isDialogOpen ?? false)) {
        Get.dialog(
          AppDialog(
            titleText: 'File Received',
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('File saved successfully to:'),
                const SizedBox(height: 8),
                SelectableText(_friendlyPath(path),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Get.back(), child: const Text('OK')),
            ],
          ),
        );
      }
    };
    _webRTCManager.addFileReceivedListener(_fileReceivedListener!);

    _incomingRequestHandler =
        (fileName, deviceId, size, transferId, remoteUserId) {
      final myUid = _authService.currentUser?.uid;
      if (myUid == null) return false;
      final isMyDevice =
          _deviceService.myDevices.any((d) => d.id == deviceId);
      if (remoteUserId != null && remoteUserId == myUid) return false;
      if (remoteUserId == null && isMyDevice) return false;
      _showAcceptDialog(fileName, deviceId, size, transferId);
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
          _addTransfer({
            'id': effectiveId,
            'fileName': fileName,
            'status': 'Downloading...',
            'progress': 0.0,
            'isDownload': true,
            'detail': null,
          });
        },
      ),
      barrierDismissible: false,
    );
  }

  /// Converts an absolute path to a short user-friendly label.
  /// '/storage/emulated/0/Download/UniShare/f.jpg' → 'Download/UniShare/f.jpg'
  String _friendlyPath(String path) {
    if (path == 'Browser Downloads') return path;
    final androidPrefix = '/storage/emulated/0/';
    if (path.startsWith(androidPrefix)) {
      return path.substring(androidPrefix.length);
    }
    // Desktop / iOS: show last 2 path segments (e.g. UniShare/file.jpg)
    final parts = path.replaceAll('\\', '/').split('/');
    if (parts.length >= 2) {
      return '${parts[parts.length - 2]}/${parts.last}';
    }
    return path;
  }
}

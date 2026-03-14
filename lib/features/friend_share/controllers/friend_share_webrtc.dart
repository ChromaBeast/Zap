part of 'friend_share_controller.dart';

extension FriendShareWebRtc on FriendShareController {
  void _bindWebRTCCallbacks() {
    _webRTCManager.onProgress = (progress) {
      final id = _activeSenderTransferId;
      if (id == null) return;
      _update(id, progress: progress);
      // Push to RTDB so recipient sees it.
      _progressService.updateProgress(id, progress);
    };

    _webRTCManager.onResume = (receivedBytes, totalBytes) {
      final activeId = _firstDownloadInProgress();
      if (activeId == null || totalBytes <= 0) return;
      final pct = ((receivedBytes / totalBytes) * 100).clamp(0, 100);
      _update(activeId, status: 'Resuming... ${pct.toStringAsFixed(0)}%');
      _telemetry.event(activeId, 'resume', data: {
        'receivedBytes': receivedBytes,
        'totalBytes': totalBytes,
      });
    };

    _webRTCManager.onFileReceived = (path) {
      // Receiver side: find the active download row.
      final activeId = _firstDownloadInProgress();
      if (activeId != null) {
        _update(activeId, status: 'Completed', progress: 1.0);
        _scheduleCleanup(activeId);
      }
      Get.dialog(AppDialog(
        titleText: 'File Received',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('File saved to:'),
            const SizedBox(height: 8),
            SelectableText(path,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('OK')),
        ],
      ));
    };
  }

  String? _firstDownloadInProgress() {
    for (final entry in _transfers.entries) {
      final t = entry.value;
      if (t['isDownload'] == true &&
          t['status'] != 'Completed' &&
          t['status'] != 'Cancelled' &&
          t['status'] != 'Failed') {
        return entry.key;
      }
    }
    return null;
  }
}

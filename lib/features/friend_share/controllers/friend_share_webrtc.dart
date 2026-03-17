part of 'friend_share_controller.dart';

extension FriendShareWebRtc on FriendShareController {
  void _bindWebRTCCallbacks() {
    _progressListener = (transferId, progress) {
      final t = _transfers[transferId];
      if (t == null) return;
      _update(transferId, progress: progress);
      if (t['isDownload'] != true) {
        // Push to RTDB so recipient sees it.
        _progressService.updateProgress(transferId, progress);
      }
    };
    _webRTCManager.addProgressListener(_progressListener!);

    _resumeListener = (transferId, receivedBytes, totalBytes) {
      final activeId =
          _transfers.containsKey(transferId) ? transferId : _firstDownloadInProgress();
      if (activeId == null || totalBytes <= 0) return;
      final pct = ((receivedBytes / totalBytes) * 100).clamp(0, 100);
      _update(activeId, status: 'Resuming... ${pct.toStringAsFixed(0)}%');
      _telemetry.event(activeId, 'resume', data: {
        'receivedBytes': receivedBytes,
        'totalBytes': totalBytes,
      });
    };
    _webRTCManager.addResumeListener(_resumeListener!);

    _senderResumeListener = (transferId, offset, totalBytes) {
      if (totalBytes <= 0) return;
      final pct = ((offset / totalBytes) * 100).clamp(0, 100);
      _update(transferId, status: 'Resuming... ${pct.toStringAsFixed(0)}%');
      _telemetry.event(transferId, 'resume_sender', data: {
        'offsetBytes': offset,
        'totalBytes': totalBytes,
      });
    };
    _webRTCManager.addSenderResumeListener(_senderResumeListener!);

    _fileReceivedListener = (path) {
      // Receiver side: find the active download row.
      final activeId = _firstDownloadInProgress();
      if (activeId != null) {
        _update(activeId, status: 'Completed', progress: 1.0);
        _scheduleCleanup(activeId);
      }
      if (!(Get.isDialogOpen ?? false)) {
        Get.dialog(AppDialog(
          titleText: 'File Received',
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('File saved to:'),
              const SizedBox(height: 8),
              SelectableText(_friendlyPath(path),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          actions: [
            TextButton(onPressed: Get.back, child: const Text('OK')),
          ],
        ));
      }
    };
    _webRTCManager.addFileReceivedListener(_fileReceivedListener!);
  }

  String? _firstDownloadInProgress() {
    for (final entry in _transfers.entries) {
      final t = entry.value;
      final status = (t['status'] as String?) ?? '';
      if (t['isDownload'] == true && !_isTerminalStatus(status)) {
        return entry.key;
      }
    }
    return null;
  }

  bool _isTerminalStatus(String status) {
    final lower = status.toLowerCase();
    return lower.startsWith('completed') ||
        lower.startsWith('cancelled') ||
        lower.startsWith('failed') ||
        lower.startsWith('rejected') ||
        lower.startsWith('no response') ||
        lower.startsWith('rate limited') ||
        lower.contains('timed out');
  }

  /// Converts an absolute path to a short user-friendly label.
  /// '/storage/emulated/0/Download/UniShare/f.jpg' → 'Download/UniShare/f.jpg'
  String _friendlyPath(String path) {
    if (path == 'Browser Downloads') return path;
    final androidPrefix = '/storage/emulated/0/';
    if (path.startsWith(androidPrefix)) {
      return path.substring(androidPrefix.length);
    }
    final parts = path.replaceAll('\\', '/').split('/');
    if (parts.length >= 2) {
      return '${parts[parts.length - 2]}/${parts.last}';
    }
    return path;
  }
}

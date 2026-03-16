part of 'local_share_controller.dart';

mixin _LocalShareWebRTCMixin on _LocalShareStateMixin, _LocalShareReceiverMixin {
  void Function(String transferId, double progress)? _progressListener;
  void Function(String transferId, int receivedBytes, int totalBytes)?
      _resumeListener;
  void Function(String transferId, int offset, int totalBytes)?
      _senderResumeListener;
  void Function(String path)? _fileReceivedListener;
  bool Function(String fileName, String deviceId, int size, String transferId,
      String? remoteUserId)? _incomingRequestHandler;

  void _bindWebRTCCallbacks() {
    _progressListener = (transferId, progress) {
      _update(transferId, progress: progress);
      if (progress >= 1.0) _scheduleCleanup(transferId);
    };
    _webRTCManager.addProgressListener(_progressListener!);

    _fileReceivedListener = (path) {
      final activeId = _activeTransferId();
      if (activeId != null) {
        _update(activeId, status: 'Completed', progress: 1.0);
        _scheduleCleanup(activeId);
      }
    };
    _webRTCManager.addFileReceivedListener(_fileReceivedListener!);

    _resumeListener = (transferId, receivedBytes, totalBytes) {
      if (totalBytes <= 0) return;
      final pct = ((receivedBytes / totalBytes) * 100).clamp(0, 100);
      _update(transferId, status: 'Resuming... ${pct.toStringAsFixed(0)}%');
    };
    _webRTCManager.addResumeListener(_resumeListener!);

    _senderResumeListener = (transferId, offset, totalBytes) {
      if (totalBytes <= 0) return;
      final pct = ((offset / totalBytes) * 100).clamp(0, 100);
      _update(transferId, status: 'Resuming... ${pct.toStringAsFixed(0)}%');
    };
    _webRTCManager.addSenderResumeListener(_senderResumeListener!);

    _incomingRequestHandler =
        (fileName, deviceId, size, transferId, remoteUserId) {
      final myUid = _authService.currentUser?.uid;
      final isMyDevice =
          _deviceService.myDevices.any((d) => d.id == deviceId);
      if (myUid == null) return false;
      if (remoteUserId != null && remoteUserId != myUid) return false;
      if (remoteUserId == null && !isMyDevice) return false;
      
      _showAcceptDialog(fileName, deviceId, size, transferId);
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
      _webRTCManager
          .removeIncomingFileRequestHandler(_incomingRequestHandler!);
    }
  }
}

part of '../webrtc_manager.dart';

extension WebRTCManagerListeners on WebRTCManager {
  void addProgressListener(
          void Function(String transferId, double progress) listener) =>
      _progressListeners.add(listener);

  void removeProgressListener(
          void Function(String transferId, double progress) listener) =>
      _progressListeners.remove(listener);

  /// Delivers a progress event as the transfer loops would, including one that
  /// lands after the transfer already ended.
  @visibleForTesting
  void debugNotifyProgress(String transferId, double progress) {
    for (final listener in List.of(_progressListeners)) {
      listener(transferId, progress);
    }
  }

  void addResumeListener(
          void Function(String transferId, int receivedBytes, int totalBytes)
              listener) =>
      _resumeListeners.add(listener);

  void removeResumeListener(
          void Function(String transferId, int receivedBytes, int totalBytes)
              listener) =>
      _resumeListeners.remove(listener);

  void addSenderResumeListener(
          void Function(String transferId, int offset, int totalBytes)
              listener) =>
      _senderResumeListeners.add(listener);

  void removeSenderResumeListener(
          void Function(String transferId, int offset, int totalBytes)
              listener) =>
      _senderResumeListeners.remove(listener);

  void addFileReceivedListener(
          void Function(String transferId, String path) listener) =>
      _fileReceivedListeners.add(listener);

  void removeFileReceivedListener(
          void Function(String transferId, String path) listener) =>
      _fileReceivedListeners.remove(listener);

  void addTransferFinalizedListener(
          void Function(WebRTCTransferFinalization finalization) listener) =>
      _transferFinalizedListeners.add(listener);

  void removeTransferFinalizedListener(
          void Function(WebRTCTransferFinalization finalization) listener) =>
      _transferFinalizedListeners.remove(listener);

  void addIncomingFileRequestHandler(
      bool Function(IncomingTransferRequest request) handler) {
    _incomingRequestHandlers.add(handler);
    _tryFlushBufferedRequest();
  }

  void removeIncomingFileRequestHandler(
          bool Function(IncomingTransferRequest request) handler) =>
      _incomingRequestHandlers.remove(handler);

  /// Lets each of [files] from [senderUid] in once, without a prompt.
  void approveIncomingFiles(
    Iterable<ApprovedIncomingFile> files, {
    String? senderUid,
  }) =>
      _incomingApprovals.approve(files, senderUid: senderUid);

  /// Takes those approvals back when the accept did not go through.
  void revokeIncomingFiles(
    Iterable<ApprovedIncomingFile> files, {
    String? senderUid,
  }) =>
      _incomingApprovals.revoke(files, senderUid: senderUid);

  void setHostedFile(PlatformFile? file) => _hostedFile = file;

  bool _dispatchIncomingRequest(IncomingTransferRequest request) {
    for (final handler in List.of(_incomingRequestHandlers)) {
      if (handler(request)) {
        return true;
      }
    }
    return false;
  }

  void _tryFlushBufferedRequest() {
    for (final entry in _sessionStore.entries) {
      final request = entry.value.bufferedIncomingRequest;
      if (request == null) continue;
      Zap.log(
        'WebRTC: Flushing buffered incoming request for '
        '${TransferDiagnosticsPolicy.publicId(entry.key)}',
      );
      if (_dispatchIncomingRequest(request)) {
        entry.value.bufferedIncomingRequest = null;
      }
    }
  }
}

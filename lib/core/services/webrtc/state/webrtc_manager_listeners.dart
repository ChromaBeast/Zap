part of '../webrtc_manager.dart';

extension WebRTCManagerListeners on WebRTCManager {
  void addProgressListener(
          void Function(String transferId, double progress) listener) =>
      _progressListeners.add(listener);

  void removeProgressListener(
          void Function(String transferId, double progress) listener) =>
      _progressListeners.remove(listener);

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

  void addFileReceivedListener(void Function(String path) listener) =>
      _fileReceivedListeners.add(listener);

  void removeFileReceivedListener(void Function(String path) listener) =>
      _fileReceivedListeners.remove(listener);

  void addIncomingFileRequestHandler(
      bool Function(String fileName, String deviceId, int size,
              String transferId, String? remoteUserId)
          handler) {
    _incomingRequestHandlers.add(handler);
    _tryFlushBufferedRequest();
  }

  void removeIncomingFileRequestHandler(
          bool Function(String fileName, String deviceId, int size,
                  String transferId, String? remoteUserId)
              handler) =>
      _incomingRequestHandlers.remove(handler);

  void setAutoAcceptNext() => _autoAcceptRemaining = 1;

  void setAutoAcceptForCount(int count) {
    if (count <= 0) return;
    _autoAcceptRemaining = count;
  }

  void setHostedFile(PlatformFile? file) => _hostedFile = file;

  bool _dispatchIncomingRequest(Map<String, dynamic> request) {
    for (final handler in List.of(_incomingRequestHandlers)) {
      if (handler(
        request['fileName'],
        request['deviceId'],
        request['size'],
        request['transferId'],
        request['remoteUserId'],
      )) {
        return true;
      }
    }
    return false;
  }

  void _tryFlushBufferedRequest() {
    if (_bufferedIncomingRequest == null) return;
    Get.log('WebRTC: Flushing buffered incoming request');
    if (_dispatchIncomingRequest(_bufferedIncomingRequest!)) {
      _bufferedIncomingRequest = null;
    }
  }
}

part of 'webrtc_manager.dart';

extension WebRTCTransferReceiver on WebRTCManager {
  Future<void> _handleIncomingMetadata(Map<String, dynamic> data) async {
    _incomingFileName = TransferStringUtils.sanitizeFilename(data['name']);
    _expectedSize = data['size'] as int? ?? 0;
    _incomingTransferId = data['id'] as String?;
    _isCompressed = data['compressed'] ?? false;
    _receivedBytes = 0;
    _endSignalPending = false; // reset in case a previous transfer left it set

    if (_expectedSize > WebRTCManager._maxFileSizeBytes) {
      Get.log(
          'WebRTC: Rejecting transfer — size $_expectedSize exceeds cap ${WebRTCManager._maxFileSizeBytes}');
      if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
        _dataChannel!
            .send(RTCDataChannelMessage(jsonEncode({'type': 'reject'})));
      }
      _incomingFileName = null;
      _expectedSize = 0;
      return;
    }

    int partialSize = 0;
    if (!kIsWeb) {
      try {
        final finalDir = await getDownloadDirectory();
        final tempPath = '${finalDir.path}/incoming_$_incomingFileName';
        final file = File(tempPath);
        if (await file.exists()) {
          partialSize = await file.length();
          if (partialSize > _expectedSize) {
            partialSize = 0;
          } else if (partialSize == _expectedSize) {
            partialSize = 0;
          }
        }
      } catch (e) {
        partialSize = 0;
      }
    }
    _receivedBytes = partialSize;
    if (_receivedBytes > 0 &&
        _expectedSize > 0 &&
        _incomingTransferId != null) {
      for (final listener in List.of(_resumeListeners)) {
        listener(_incomingTransferId!, _receivedBytes, _expectedSize);
      }
      Get.log(
          'WebRTC: Resuming transfer at $_receivedBytes / $_expectedSize bytes');
    }

    Get.log('Incoming file: $_incomingFileName (compressed: $_isCompressed)');

    if (_isInitiator || _autoAcceptRemaining > 0) {
      if (_autoAcceptRemaining > 0) {
        _autoAcceptRemaining -= 1;
      }
      Get.log('Auto-accepting requested file (pre-authorized)');
      acceptIncomingTransfer();
      return;
    }

    try {
      if (Get.isRegistered<NotificationService>()) {
        Get.find<NotificationService>().showTransferNotification(
          title: 'Incoming Transfer',
          body: '$_incomingFileName is being shared with you',
        );
      }
    } catch (e) {
      Get.log('Error showing local notification: $e');
    }

    if (_incomingTransferId != null) {
      final request = {
        'fileName': _incomingFileName,
        'deviceId': _remoteDeviceId ?? 'Unknown',
        'size': _expectedSize,
        'transferId': _incomingTransferId,
        'remoteUserId': _remoteUserId,
      };
      if (!_dispatchIncomingRequest(request)) {
        Get.log('WebRTC: No listener for incoming request, buffering...');
        _bufferedIncomingRequest = request;
      }
    }
  }

  void acceptIncomingTransfer() async {
    if (_incomingFileName == null) return;

    Get.log('Accepting transfer: $_incomingFileName');

    if (kIsWeb) {
      _webReceivedChunks.clear();
      _fileSink = true;
    } else {
      final finalDir = await getDownloadDirectory();
      final tempPath = '${finalDir.path}/incoming_$_incomingFileName';
      
      final file = File(tempPath);
      _fileSink = file.openWrite(
          mode: _receivedBytes > 0 ? FileMode.append : FileMode.write);
    }

    if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      _dataChannel!.send(RTCDataChannelMessage(jsonEncode({
        'type': 'accept',
        'offset': _receivedBytes,
      })));
    }
  }

  void rejectIncomingTransfer() {
    Get.log('Rejecting transfer');
    _incomingFileName = null;
    _expectedSize = 0;
    _fileSink = null;

    if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      _dataChannel!.send(RTCDataChannelMessage(jsonEncode({'type': 'reject'})));
    }
  }

  void _handleIncomingChunk(Uint8List chunk) {
    if (_fileSink == null) return;

    if (kIsWeb) {
      _webReceivedChunks.addAll(chunk);
    } else {
      (_fileSink as IOSink).add(chunk);
    }

    _receivedBytes += chunk.length;
    if (_expectedSize > 0 && _incomingTransferId != null) {
      for (final listener in List.of(_progressListeners)) {
        listener(_incomingTransferId!, _receivedBytes / _expectedSize);
      }
    }

    // If 'end' arrived before this chunk (deferred finalization),
    // trigger finalization now that all bytes are present.
    if (_endSignalPending && _receivedBytes >= _expectedSize) {
      _endSignalPending = false;
      Get.log('WebRTC: All bytes received after deferred end — finalizing');
      _finalizeFile();
    }
  }
}

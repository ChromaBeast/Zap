part of 'webrtc_manager.dart';

extension WebRTCConnectionHandlerData on WebRTCManager {
  /// Configures data channel listeners for messages and state changes.
  void _setupDataChannel(RTCDataChannel channel) {
    _dataChannel = channel;
    Get.log('Data channel setup: ${channel.label}');
    dataChannelState.value = channel.state.toString();

    void maybeSendData() async {
      if (channel.state == RTCDataChannelState.RTCDataChannelOpen &&
          _hostedFile != null) {
        Get.log('Data channel open, sending hosted file: ${_hostedFile?.name}');
        final fileToUpload = _hostedFile!;

        try {
          await sendData(
            name: fileToUpload.name,
            size: fileToUpload.size,
            createStream: (offset) {
              if (kIsWeb) {
                if (fileToUpload.readStream != null) {
                  return fileToUpload.readStream!;
                }
                return Stream.value(fileToUpload.bytes!.toList());
              } else {
                return File(fileToUpload.path!).openRead(offset);
              }
            },
          );
          _hostedFile = null;
        } catch (e) {
          Get.log('Error sending hosted file: $e');
        }
      }
    }

    channel.onDataChannelState = (state) {
      Get.log('Data channel state changed: $state');
      dataChannelState.value = state.toString();
      maybeSendData();
    };

    maybeSendData();

    channel.onMessage = (RTCDataChannelMessage message) async {
      if (!message.isBinary) {
        final data = jsonDecode(message.text);
        if (data['type'] == 'metadata') {
          _handleIncomingMetadata(data);
        } else if (data['type'] == 'end') {
          // Guard against premature finalization: on Android, bufferedAmount
          // reporting is coarse so 'end' can arrive before the last chunks.
          // Only finalize immediately if we've received all expected bytes;
          // otherwise set the pending flag and let _handleIncomingChunk
          // trigger finalization when the last byte arrives.
          if (_expectedSize == 0 || _receivedBytes >= _expectedSize) {
            await _finalizeFile();
          } else {
            _endSignalPending = true;
            Get.log('WebRTC: end received early '
                '($_receivedBytes/$_expectedSize bytes), deferring finalization');
          }
        } else if (data['type'] == 'accept') {
          _transferAcceptanceCompleter?.complete(data['offset'] ?? 0);
        } else if (data['type'] == 'reject') {
          _transferAcceptanceCompleter?.completeError('Rejected');
        }
      } else {
        _handleIncomingChunk(message.binary);
      }
    };
  }
}

part of 'webrtc_manager.dart';

extension WebRTCConnectionHandlerData on WebRTCManager {
  /// Configures data channel listeners for messages and state changes.
  void _setupDataChannel(RTCDataChannel channel) {
    _dataChannel = channel;
    Get.log('Data channel setup: ${channel.label}');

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
      maybeSendData();
    };

    maybeSendData();

    channel.onMessage = (RTCDataChannelMessage message) async {
      if (!message.isBinary) {
        final data = jsonDecode(message.text);
        if (data['type'] == 'metadata') {
          _handleIncomingMetadata(data);
        } else if (data['type'] == 'end') {
          await _finalizeFile();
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

part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerData on WebRTCManager {
  /// Configures data channel listeners for messages and state changes.
  void _setupDataChannel(
    RTCDataChannel channel, {
    String? transferSessionId,
  }) {
    if (transferSessionId != null) {
      _resolveSessionForTransfer(transferSessionId, activate: true);
    }
    _dataChannel = channel;
    Get.log('Data channel setup: ${channel.label}');
    dataChannelState.value = channel.state.toString();
    _logTransferState('data_channel_setup', data: {
      'label': channel.label,
      'state': channel.state.toString(),
    });

    void maybeSendData() async {
      if (transferSessionId != null) {
        _resolveSessionForTransfer(transferSessionId, activate: true);
      }
      if (channel.state == RTCDataChannelState.RTCDataChannelOpen &&
          _hostedFile != null) {
        Get.log('Data channel open, sending hosted file: ${_hostedFile?.name}');
        _logTransferState('hosted_file_send_start', data: {
          'fileName': _hostedFile?.name,
          'fileSize': _hostedFile?.size,
        });
        final fileToUpload = _hostedFile!;

        try {
          await sendData(
            name: fileToUpload.name,
            size: fileToUpload.size,
            transferSessionId: transferSessionId,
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
          _logTransferState('hosted_file_send_complete');
        } catch (e) {
          Get.log('Error sending hosted file: $e');
          _logTransferState('hosted_file_send_failed', data: {
            'error': e.toString(),
          });
        }
      }
    }

    channel.onDataChannelState = (state) {
      Get.log('Data channel state changed: $state');
      dataChannelState.value = state.toString();
      _logTransferState('data_channel_state_changed', data: {
        'state': state.toString(),
        'label': channel.label,
      });
      maybeSendData();
    };

    maybeSendData();

    channel.onMessage = (RTCDataChannelMessage message) async {
      if (transferSessionId != null) {
        _resolveSessionForTransfer(transferSessionId, activate: true);
      }
      if (!message.isBinary) {
        final data = jsonDecode(message.text);
        _logTransferState('data_channel_message_text',
            transferId: data['id'],
            data: {
              'messageType': data['type'],
            });
        if (data['type'] == 'metadata') {
          _handleIncomingMetadata(
            IncomingTransferMetadata.fromMap(Map<String, dynamic>.from(data)),
            transferSessionId: transferSessionId,
          );
        } else if (data['type'] == 'end') {
          if (_expectedSize == 0 || _receivedBytes >= _expectedSize) {
            await _finalizeFile(transferSessionId: transferSessionId);
          } else {
            _endSignalPending = true;
            Get.log('WebRTC: end received early '
                '($_receivedBytes/$_expectedSize bytes), deferring finalization');
            _logTransferState('receive_end_deferred', data: {
              'receivedBytes': _receivedBytes,
              'expectedBytes': _expectedSize,
            });
          }
        } else if (data['type'] == 'accept') {
          _transferAcceptanceCompleter?.complete(data['offset'] ?? 0);
        } else if (data['type'] == 'reject') {
          _transferAcceptanceCompleter?.completeError('Rejected');
        }
      } else {
        if (_incomingTransferId != null &&
            _expectedSize > 0 &&
            _receivedBytes == 0) {
          _logTransferState('data_channel_first_binary_chunk',
              transferId: _incomingTransferId,
              data: {
                'chunkBytes': message.binary.length,
              });
        }
        _handleIncomingChunk(
          message.binary,
          transferSessionId: transferSessionId,
        );
      }
    };
  }
}

part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerData on WebRTCManager {
  /// Configures data channel listeners for messages and state changes.
  void _setupDataChannel(
    RTCDataChannel channel, {
    String? transferSessionId,
  }) {
    bool activateExistingSession() {
      if (transferSessionId == null) {
        return true;
      }
      final session = _sessionStore.sessionFor(transferSessionId);
      if (session == null) {
        Get.log(
            'WebRTC: Ignoring data channel callback for closed session $transferSessionId');
        return false;
      }
      if (_sessionStore.currentSessionKey != transferSessionId) {
        _sessionStore.switchToSession(transferSessionId);
      }
      _syncConnectionObservablesFrom(session);
      return true;
    }

    if (!activateExistingSession()) {
      unawaited(channel.close());
      return;
    }
    if (transferSessionId != null) {
      _sessionStore.sessionFor(transferSessionId)?.dataChannel = channel;
      _updateSessionConnectionSnapshot(
        transferSessionId,
        dataChannelStateValue: channel.state.toString(),
      );
    } else {
      _dataChannel = channel;
    }
    Get.log('Data channel setup: ${channel.label}');
    _logTransferState('data_channel_setup', data: {
      'label': channel.label,
      'state': channel.state.toString(),
    });

    void maybeSendData() async {
      if (!activateExistingSession()) {
        return;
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
          if (kIsWeb &&
              fileToUpload.readStream == null &&
              fileToUpload.bytes == null) {
            _hostedFile = null;
            const errorMessage =
                'The selected file could not be read in this session.';
            Get.log('Error sending hosted file: selected file unavailable');
            _logTransferState('hosted_file_send_failed', data: {
              'error': 'Selected file is unavailable in this browser session',
            });
            if (kIsWeb || !Get.isRegistered<NotificationService>()) {
              Get.snackbar('Transfer failed', errorMessage);
            } else {
              unawaited(
                  Get.find<NotificationService>().showTransferNotification(
                title: 'Transfer failed',
                body: errorMessage,
                stage: TransferNotificationStage.failed,
              ));
            }
            return;
          }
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
          if (kIsWeb || !Get.isRegistered<NotificationService>()) {
            Get.snackbar(
              'Transfer failed',
              'The selected file could not be read in this session.',
            );
          } else {
            unawaited(Get.find<NotificationService>().showTransferNotification(
              title: 'Transfer failed',
              body: 'The selected file could not be read in this session.',
              stage: TransferNotificationStage.failed,
            ));
          }
        }
      }
    }

    channel.onDataChannelState = (state) {
      if (!activateExistingSession()) {
        return;
      }
      Get.log('Data channel state changed: $state');
      if (transferSessionId != null) {
        _updateSessionConnectionSnapshot(
          transferSessionId,
          dataChannelStateValue: state.toString(),
        );
      } else {
        dataChannelState.value = state.toString();
      }
      _logTransferState('data_channel_state_changed', data: {
        'state': state.toString(),
        'label': channel.label,
      });
      maybeSendData();
    };

    maybeSendData();

    channel.onMessage = (RTCDataChannelMessage message) async {
      if (!activateExistingSession()) {
        return;
      }
      if (!message.isBinary) {
        try {
          final decoded = jsonDecode(message.text);
          if (decoded is! Map) {
            throw FormatException('Expected message object');
          }
          final data = Map<String, dynamic>.from(decoded);
          _logTransferState('data_channel_message_text',
              transferId: data['id'],
              data: {
                'messageType': data['type'],
              });
          if (data['type'] == 'metadata') {
            final metadata = IncomingTransferMetadata.fromMap(data);
            await _handleIncomingMetadata(
              metadata,
              transferSessionId: transferSessionId,
            );
          } else if (data['type'] == 'end') {
            _endSignalPending = true;
            Get.log('WebRTC: end received, checking if finalization is ready');
            _logTransferState('receive_end_pending', data: {
              'receivedBytes': _receivedBytes,
              'expectedBytes': _expectedSize,
            });
            await _finalizeIncomingTransferIfReady(
              transferSessionId: transferSessionId,
            );
          } else if (data['type'] == 'receive_finalized') {
            final finalization = WebRTCTransferFinalization.fromMap(data);
            _pendingTransferFinalizationAcks
                .remove(finalization.transferId)
                ?.complete(finalization);
            _logTransferState('receive_finalized_ack',
                transferId: finalization.transferId,
                data: {
                  'status': finalization.status,
                  if (finalization.detail != null)
                    'detail': finalization.detail,
                });
          } else if (data['type'] == 'accept') {
            _transferAcceptanceCompleter?.complete(
              (data['offset'] as num?)?.toInt() ?? 0,
            );
          } else if (data['type'] == 'reject') {
            _transferAcceptanceCompleter?.completeError('Rejected');
          }
        } on FormatException catch (e) {
          Get.log('Ignoring malformed data channel message: $e');
          _logTransferState('data_channel_message_malformed', data: {
            'error': e.toString(),
          });
        } catch (e) {
          Get.log('Ignoring malformed data channel message: $e');
          _logTransferState('data_channel_message_malformed', data: {
            'error': e.toString(),
          });
        }
      } else {
        if (_fileSink == null) {
          _bufferedIncomingChunks.add(Uint8List.fromList(message.binary));
          _logTransferState('receive_chunk_buffered_pre_metadata',
              transferId: _incomingTransferId,
              data: {
                'chunkBytes': message.binary.length,
                'bufferedCount': _bufferedIncomingChunks.length,
              });
          return;
        }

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

part of '../webrtc_manager.dart';
extension WebRTCConnectionHandlerData on WebRTCManager {
  /// Configures data channel listeners for messages and state changes.
  void _setupDataChannel(
    RTCDataChannel channel, {
    String? transferSessionId,
  }) {
    WebRTCTransferSession? existingSession() {
      if (transferSessionId == null) {
        return _session;
      }
      final session = _sessionStore.sessionFor(transferSessionId);
      if (session == null) {
        AppResources.log(
            'WebRTC: Ignoring data channel callback for closed session $transferSessionId');
      }
      return session;
    }
    final initialSession = existingSession();
    if (initialSession == null) {
      unawaited(channel.close());
      return;
    }
    if (transferSessionId != null) {
      initialSession.dataChannel = channel;
      _updateSessionConnectionSnapshot(
        transferSessionId,
        dataChannelStateValue: channel.state.toString(),
      );
    } else {
      _dataChannel = channel;
    }
    AppResources.log('Data channel setup: ${channel.label}');
    _logTransferState('data_channel_setup', data: {
      'label': channel.label,
      'state': channel.state.toString(),
    });
    void maybeSendData() async {
      final session = existingSession();
      if (session == null) {
        return;
      }
      if (channel.state == RTCDataChannelState.RTCDataChannelOpen &&
          session.hostedFile != null) {
        AppResources.log(
            'Data channel open, sending hosted file: ${session.hostedFile?.name}');
        _logTransferState('hosted_file_send_start',
            transferId: transferSessionId,
            data: {
              'fileName': session.hostedFile?.name,
              'fileSize': session.hostedFile?.size,
            });
        final fileToUpload = session.hostedFile!;
        try {
          if (kIsWeb &&
              fileToUpload.readStream == null &&
              fileToUpload.bytes == null) {
            session.hostedFile = null;
            const errorMessage =
                'The selected file could not be read in this session.';
            AppResources.log('Error sending hosted file: selected file unavailable');
            _logTransferState('hosted_file_send_failed',
                transferId: transferSessionId,
                data: {
                  'error':
                      'Selected file is unavailable in this browser session',
                });
            if (kIsWeb || !AppResources.isRegistered<NotificationService>()) {
              AppResources.snackbar('Transfer failed', errorMessage);
            } else {
              unawaited(
                  AppResources.find<NotificationService>().showTransferNotification(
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
          session.hostedFile = null;
          _logTransferState('hosted_file_send_complete',
              transferId: transferSessionId);
        } catch (e) {
          AppResources.log('Error sending hosted file: $e');
          _logTransferState('hosted_file_send_failed',
              transferId: transferSessionId,
              data: {
                'error': e.toString(),
              });
          if (kIsWeb || !AppResources.isRegistered<NotificationService>()) {
            AppResources.snackbar(
              'Transfer failed',
              'The selected file could not be read in this session.',
            );
          } else {
            unawaited(AppResources.find<NotificationService>().showTransferNotification(
              title: 'Transfer failed',
              body: 'The selected file could not be read in this session.',
              stage: TransferNotificationStage.failed,
            ));
          }
        }
      }
    }
    channel.onDataChannelState = (state) {
      final session = existingSession();
      if (session == null) {
        return;
      }
      AppResources.log('Data channel state changed: $state');
      if (transferSessionId != null) {
        _updateSessionConnectionSnapshot(
          transferSessionId,
          dataChannelStateValue: state.toString(),
        );
      } else {
        dataChannelState.value = state.toString();
      }
      _logTransferState('data_channel_state_changed',
          transferId: transferSessionId,
          data: {
            'state': state.toString(),
            'label': channel.label,
          });
      maybeSendData();
    };
    maybeSendData();
    channel.onMessage = (RTCDataChannelMessage message) async {
      final session = existingSession();
      if (session == null) {
        return;
      }
      if (!message.isBinary) {
        try {
          final decoded = jsonDecode(message.text);
          if (decoded is! Map) {
            throw FormatException('Expected message object');
          }
          final data = Map<String, dynamic>.from(decoded);
          final messageType = data['type']?.toString();
          final messageTransferId =
              data['id']?.toString() ?? data['transferId']?.toString();
          _logTransferState('data_channel_message_text',
              transferId: messageTransferId ?? transferSessionId,
              data: {
                'messageType': messageType,
              });
          if (_sessionCancelMatches(
                session,
                transferId: messageTransferId,
              ) &&
              messageType != 'cancel') {
            _logTransferState('data_channel_message_ignored_cancelled',
                transferId: messageTransferId ?? transferSessionId,
                data: {
                  'messageType': messageType,
                });
            return;
          }
          if (messageType == 'crypto_init') {
            await _handleIncomingCryptoInit(
              session,
              data,
              transferSessionId: transferSessionId,
            );
          } else if (messageType == 'crypto_ready') {
            await _handleIncomingCryptoReady(session, data);
          } else if (messageType == 'metadata') {
            final metadata = IncomingTransferMetadata.fromMap(data);
            await _handleIncomingMetadata(
              metadata,
              transferSessionId: transferSessionId,
            );
          } else if (messageType == 'metadata_encrypted') {
            final metadata = IncomingTransferMetadata.fromMap(
              await _decryptIncomingMetadata(session, data),
            );
            await _handleIncomingMetadata(
              metadata,
              transferSessionId: transferSessionId,
            );
          } else if (messageType == 'end') {
            session.endSignalPending = true;
            AppResources.log('WebRTC: end received, checking if finalization is ready');
            _logTransferState('receive_end_pending',
                transferId: session.incomingTransferId ?? transferSessionId,
                data: {
                  'receivedBytes': session.receivedBytes,
                  'expectedBytes': session.expectedSize,
                });
            await _finalizeIncomingTransferIfReady(
              transferSessionId: transferSessionId,
            );
          } else if (messageType == 'receive_finalized') {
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
                  if (finalization.actor != null) 'actor': finalization.actor,
                  if (finalization.reason != null)
                    'reason': finalization.reason,
                });
          } else if (messageType == 'accept') {
            session.transferAcceptanceCompleter?.complete(
              (data['offset'] as num?)?.toInt() ?? 0,
            );
          } else if (messageType == 'reject') {
            session.transferAcceptanceCompleter?.completeError('Rejected');
          } else if (messageType == 'cancel') {
            final actor = data['actor']?.toString() ?? 'remote';
            final reason = data['reason']?.toString() ?? 'user_cancelled';
            await cancelActiveTransfer(
              transferId: messageTransferId,
              transferSessionId: transferSessionId,
              actor: actor,
              reason: reason,
              notifyRemote: false,
            );
          }
        } on FormatException catch (e) {
          AppResources.log('Ignoring malformed data channel message: $e');
          _logTransferState('data_channel_message_malformed',
              transferId: transferSessionId,
              data: {
                'error': e.toString(),
              });
        } catch (e) {
          AppResources.log('Ignoring malformed data channel message: $e');
          _logTransferState('data_channel_message_malformed',
              transferId: transferSessionId,
              data: {
                'error': e.toString(),
              });
        }
      } else {
        if (_sessionCancelMatches(session, transferId: session.incomingTransferId)) {
          _logTransferState('receive_chunk_ignored_cancelled',
              transferId: session.incomingTransferId ?? transferSessionId,
              data: {
                'chunkBytes': message.binary.length,
              });
          return;
        }
        if (session.fileSink == null) {
          session.bufferedIncomingChunks
              .add(Uint8List.fromList(message.binary));
          _logTransferState('receive_chunk_buffered_pre_metadata',
              transferId: session.incomingTransferId ?? transferSessionId,
              data: {
                'chunkBytes': message.binary.length,
                'bufferedCount': session.bufferedIncomingChunks.length,
              });
          return;
        }
        if (session.incomingTransferId != null &&
            session.expectedSize > 0 &&
            session.receivedBytes == 0) {
          session.incomingFirstByteAt ??= DateTime.now();
          _logTransferState('data_channel_first_binary_chunk',
              transferId: session.incomingTransferId,
              data: {
                'chunkBytes': message.binary.length,
                if (session.outgoingStartedAt != null &&
                    session.incomingFirstByteAt != null)
                  'elapsedMs': session.incomingFirstByteAt!
                      .difference(session.outgoingStartedAt!)
                      .inMilliseconds,
              });
        }
        _handleIncomingChunk(
          await _decodeIncomingBinaryChunk(session, message.binary),
          transferSessionId: transferSessionId,
        );
      }
    };
  }
}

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
        Zap.log(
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
    Zap.log('Data channel setup: ${channel.label}');
    _logTransferState('data_channel_setup', data: {
      'label': channel.label,
      'state': channel.state.toString(),
    });
    if (channel.state == RTCDataChannelState.RTCDataChannelOpen &&
        initialSession.preGeneratedCryptoKeyPair == null) {
      X25519().newKeyPair().then((kp) {
        initialSession.preGeneratedCryptoKeyPair = kp;
      }).catchError((_) {});
    }
    void maybeSendData() async {
      final session = existingSession();
      if (session == null) {
        return;
      }
      if (channel.state == RTCDataChannelState.RTCDataChannelOpen &&
          session.hostedFile != null) {
        final fileToUpload = session.hostedFile!;
        final fileSize =
            await fileToUpload.length() ?? fileToUpload.lengthSync() ?? 0;
        Zap.log(
            'Data channel open, sending hosted file: ${fileToUpload.name}');
        _logTransferState('hosted_file_send_start',
            transferId: transferSessionId,
            data: {
              'fileName': fileToUpload.name,
              'fileSize': fileSize,
            });
        try {
          await sendData(
            name: fileToUpload.name,
            size: fileSize,
            transferSessionId: transferSessionId,
            createStream: (offset) {
              if (kIsWeb) {
                return fileToUpload.readAsByteStream();
              } else {
                return File(fileToUpload.path!).openRead(offset);
              }
            },
          );
          session.hostedFile = null;
          _logTransferState('hosted_file_send_complete',
              transferId: transferSessionId);
        } catch (e) {
          Zap.log('Error sending hosted file: $e');
          _logTransferState('hosted_file_send_failed',
              transferId: transferSessionId,
              data: {'error': e.toString()});
          if (kIsWeb || !Zap.isRegistered<NotificationService>()) {
            Zap.snackbar(
              'Transfer failed',
              'The selected file could not be read in this session.',
            );
          } else {
            unawaited(Zap.find<NotificationService>().showTransferNotification(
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
      if (session == null) return;
      if (transferSessionId != null && !identical(session.dataChannel, channel)) {
        Zap.log('WebRTC: Ignoring state change from stale data channel');
        return;
      }
      if (transferSessionId == null && !identical(_dataChannel, channel)) {
        Zap.log('WebRTC: Ignoring state change from stale data channel');
        return;
      }
      Zap.log('Data channel state changed: $state');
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
          data: {'state': state.toString(), 'label': channel.label});
      if (state == RTCDataChannelState.RTCDataChannelOpen &&
          session.preGeneratedCryptoKeyPair == null) {
        X25519().newKeyPair().then((kp) {
          session.preGeneratedCryptoKeyPair = kp;
        }).catchError((_) {});
      }
      if (state == RTCDataChannelState.RTCDataChannelOpen &&
          session.dataChannelOpenListeners.isNotEmpty) {
        // Hand the open event straight to waitUntilConnected. Draining the list
        // first keeps a listener that re-enters this path from looping.
        final openListeners = List.of(session.dataChannelOpenListeners);
        session.dataChannelOpenListeners.clear();
        for (final listener in openListeners) {
          listener();
        }
      }
      maybeSendData();
    };
    maybeSendData();
    channel.onMessage = (RTCDataChannelMessage message) {
      final session = existingSession();
      if (session == null) return;
      if (transferSessionId != null && !identical(session.dataChannel, channel)) {
        Zap.log('WebRTC: Ignoring message from stale data channel');
        return;
      }
      if (transferSessionId == null && !identical(_dataChannel, channel)) {
        Zap.log('WebRTC: Ignoring message from stale data channel');
        return;
      }
      if (!message.isBinary) {
        _handleDataChannelTextMessage(
          message,
          session: session,
          channel: channel,
          transferSessionId: transferSessionId,
          existingSession: existingSession,
        );
      } else {
        _handleDataChannelBinaryMessage(
          message,
          session: session,
          channel: channel,
          transferSessionId: transferSessionId,
        );
      }
    };
  }
}

part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerData on WebRTCManager {
  /// Configures data channel listeners for messages and state changes.
  void _setupDataChannel(
    RTCDataChannel channel, {
    String? transferSessionId,
  }) {
    final binding = _DataChannelBinding(this, channel, transferSessionId);
    final initialSession = binding.existingSession();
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
      binding.preGenerateCryptoKey(initialSession);
    }
    channel.onDataChannelState = binding.onState;
    binding.maybeSendData();
    channel.onMessage = binding.onMessage;
  }
}

/// The listeners of one data channel and the session they belong to. Stale
/// callbacks, from a channel the session has since replaced, are ignored.
class _DataChannelBinding {
  _DataChannelBinding(this.manager, this.channel, this.transferSessionId);

  final WebRTCManager manager;
  final RTCDataChannel channel;
  final String? transferSessionId;

  WebRTCTransferSession? existingSession() {
    final id = transferSessionId;
    if (id == null) {
      return manager._session;
    }
    final session = manager._sessionStore.sessionFor(id);
    if (session == null) {
      Zap.log('WebRTC: Ignoring data channel callback for closed session $id');
    }
    return session;
  }

  bool _isStale(WebRTCTransferSession session) {
    if (transferSessionId != null) {
      return !identical(session.dataChannel, channel);
    }
    return !identical(manager._dataChannel, channel);
  }

  void preGenerateCryptoKey(WebRTCTransferSession session) {
    X25519().newKeyPair().then((kp) {
      session.preGeneratedCryptoKeyPair = kp;
    }).catchError((_) {});
  }

  void maybeSendData() async {
    final session = existingSession();
    if (session == null) {
      return;
    }
    if (channel.state == RTCDataChannelState.RTCDataChannelOpen &&
        session.hostedFile != null) {
      await _sendHostedFile(session, session.hostedFile!);
    }
  }

  Future<void> _sendHostedFile(
    WebRTCTransferSession session,
    PlatformFile fileToUpload,
  ) async {
    Zap.log('Data channel open, sending hosted file: ${fileToUpload.name}');
    manager._logTransferState('hosted_file_send_start',
        transferId: transferSessionId,
        data: {
          'fileName': fileToUpload.name,
        });
    try {
      final source = await ShareableFile.fromPlatformFile(fileToUpload);
      // A trailer-capable peer gets the digest in `end`, hashed while the
      // file streams; an older peer still waits for it up front.
      await manager.sendData(
        name: fileToUpload.name,
        size: source.size,
        computeSha256: () => TransferChecksum.sha256ForShareableFile(source),
        transferSessionId: transferSessionId,
        createStream: source.openRead,
      );
      session.hostedFile = null;
      manager._logTransferState('hosted_file_send_complete',
          transferId: transferSessionId);
    } catch (e) {
      Zap.log('Error sending hosted file: $e');
      manager._logTransferState('hosted_file_send_failed',
          transferId: transferSessionId, data: {'error': e.toString()});
      if (kIsWeb || !Zap.isRegistered<NotificationService>()) {
        Zap.snackbar(
          'Transfer failed',
          'The selected file could not be read in this session.',
        );
      } else {
        unawaited(Zap.find<NotificationService>().showTransferNotification(
          title: AppCopy.text('ui8f6e8163'),
          body: AppCopy.text('ui8e848f3'),
          stage: TransferNotificationStage.failed,
        ));
      }
    }
  }

  void onState(RTCDataChannelState state) {
    final session = existingSession();
    if (session == null) return;
    if (_isStale(session)) {
      Zap.log('WebRTC: Ignoring state change from stale data channel');
      return;
    }
    Zap.log('Data channel state changed: $state');
    final id = transferSessionId;
    if (id != null) {
      manager._updateSessionConnectionSnapshot(
        id,
        dataChannelStateValue: state.toString(),
      );
    } else {
      manager.dataChannelState.value = state.toString();
    }
    manager._logTransferState('data_channel_state_changed',
        transferId: id,
        data: {'state': state.toString(), 'label': channel.label});
    if (state == RTCDataChannelState.RTCDataChannelOpen &&
        session.preGeneratedCryptoKeyPair == null) {
      preGenerateCryptoKey(session);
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
  }

  void onMessage(RTCDataChannelMessage message) {
    final session = existingSession();
    if (session == null) return;
    if (_isStale(session)) {
      Zap.log('WebRTC: Ignoring message from stale data channel');
      return;
    }
    if (!message.isBinary) {
      manager._handleDataChannelTextMessage(
        message,
        session: session,
        channel: channel,
        transferSessionId: transferSessionId,
        existingSession: existingSession,
      );
    } else {
      manager._handleDataChannelBinaryMessage(
        message,
        session: session,
        channel: channel,
        transferSessionId: transferSessionId,
      );
    }
  }
}

part of '../webrtc_manager.dart';

extension WebRTCLanReceiver on WebRTCManager {
  /// Opens a one-shot listener and offers it to the sender. Called just before
  /// `accept`, so the offer reaches the sender first on the ordered channel and
  /// the sender has finished dialing by the time it sees the accept. Any
  /// failure leaves the transfer on the data channel.
  Future<void> _offerLanUpgrade(
    WebRTCTransferSession session, {
    String? transferSessionId,
  }) async {
    final transferId = session.incomingTransferId;
    final cryptoState = session.cryptoState;
    if (transferId == null ||
        cryptoState == null ||
        cryptoState.transferId != transferId ||
        session.connectionProfile != WebRTCConnectionProfile.lanOptimized ||
        session.expectedSize - session.receivedBytes < _lanUpgradeMinBytes ||
        session.isCompressed ||
        !_lanFastPathEligible(session)) {
      return;
    }
    try {
      final host = await lanHostResolver();
      if (host == null) return;
      _closeLanLinks(session);
      final listener = await WebRTCLanListener.bind(transferId: transferId);
      session.lanListener = listener;
      _sendLanControl(session, {
        'type': 'lan_upgrade_offer',
        'id': transferId,
        'host': host,
        'port': listener.port,
        'token': base64UrlEncode(listener.token),
      });
      unawaited(_awaitLanConnection(
        session,
        listener,
        cryptoState,
        transferSessionId: transferSessionId,
      ));
    } catch (error) {
      Zap.log('WebRTC LAN offer failed: $error');
    }
  }

  Future<void> _awaitLanConnection(
    WebRTCTransferSession session,
    WebRTCLanListener listener,
    WebRTCAppLayerCryptoState cryptoState, {
    String? transferSessionId,
  }) async {
    final socket = await listener.acceptOne();
    if (session.lanListener == listener) session.lanListener = null;
    if (socket == null) {
      _logTransferState('lan_upgrade_no_connection',
          transferId: cryptoState.transferId);
      return;
    }
    if (session.cryptoState != cryptoState) {
      socket.close();
      return;
    }
    final cipher = await _newLanSocketCipher(cryptoState, listener.token);
    final link = WebRTCLanRecvLink(
      socket: socket,
      cipher: cipher,
      transferId: cryptoState.transferId,
    );
    session.lanRecv?.close();
    session.lanRecv = link;
    _logTransferState('lan_upgrade_receiving',
        transferId: cryptoState.transferId);
    socket.frames.listen(
      (frame) => _onLanFrame(session, link, frame,
          transferSessionId: transferSessionId),
      onDone: () => _onLanSocketEnded(session, link),
      cancelOnError: true,
    );
  }

  void _onLanFrame(
    WebRTCTransferSession session,
    WebRTCLanRecvLink link,
    Uint8List frame, {
    String? transferSessionId,
  }) {
    final channel = session.dataChannel;
    if (channel == null || link.finished) return;
    _handleDataChannelBinaryMessage(
      RTCDataChannelMessage.fromBinary(frame),
      session: session,
      channel: channel,
      transferSessionId: transferSessionId,
      cipher: link.cipher,
    );
    final received = session.incomingChunkIndex;
    if (link.flushTarget >= 0 && received >= link.flushTarget) {
      _confirmLanFlush(session, link);
    } else if (received - link.lastAcked >= 8) {
      link.lastAcked = received;
      _sendLanControl(session, {
        'type': 'lan_ack',
        'id': link.transferId,
        'n': received,
      });
    }
  }

  void _confirmLanFlush(WebRTCTransferSession session, WebRTCLanRecvLink link) {
    link.finished = true;
    link.lastAcked = session.incomingChunkIndex;
    _sendLanControl(session, {
      'type': 'lan_ack',
      'id': link.transferId,
      'n': session.incomingChunkIndex,
    });
  }

  /// The socket ended before the sender's flush was confirmed: tell the sender
  /// the first frame still missing so it can replay from the data channel.
  void _onLanSocketEnded(
      WebRTCTransferSession session, WebRTCLanRecvLink link) {
    if (link.finished) return;
    link.finished = true;
    _logTransferState('lan_upgrade_dropped',
        transferId: link.transferId,
        data: {'next': session.incomingChunkIndex});
    _sendLanControl(session, {
      'type': 'lan_fallback',
      'id': link.transferId,
      'next': session.incomingChunkIndex,
    });
  }

  void _handleLanFlush(
      WebRTCTransferSession session, Map<String, dynamic> data) {
    final link = session.lanRecv;
    final total = (data['n'] as num?)?.toInt();
    if (link == null || total == null || data['id'] != link.transferId) return;
    link.flushTarget = total;
    if (session.incomingChunkIndex >= total) _confirmLanFlush(session, link);
  }
}

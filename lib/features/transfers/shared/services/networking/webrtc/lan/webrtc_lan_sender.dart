part of '../webrtc_manager.dart';

extension WebRTCLanSender on WebRTCManager {
  /// Dials the receiver's offered listener. Runs on the control queue, so the
  /// `accept` that follows the offer is only processed once the dial has
  /// either succeeded or timed out; the transfer then starts on whichever
  /// transport won. Every failure path leaves `lanSend` unset.
  ///
  /// Only for a transfer that is on the local network, and once per transfer:
  /// otherwise the peer could have this device probe hosts and ports for it.
  Future<void> _handleLanUpgradeOffer(
    WebRTCTransferSession session,
    Map<String, dynamic> data,
  ) async {
    final transferId = data['id']?.toString();
    final cryptoState = session.cryptoState;
    if (transferId == null ||
        session.transferAcceptanceCompleter == null ||
        session.lanSend != null ||
        cryptoState == null ||
        cryptoState.transferId != transferId ||
        session.lanOfferTriedTransferId == transferId ||
        !_isLanSession(session) ||
        !_lanFastPathEligible(session)) {
      return;
    }
    session.lanOfferTriedTransferId = transferId;
    // The route is read when the connection opens, which may still be under
    // way; ask again rather than go by the profile alone.
    await _logSelectedCandidatePair(
      trigger: 'lan_upgrade_offer',
      transferSessionId:
          _sessionStore.findSessionKey((other) => identical(other, session)),
    ).timeout(const Duration(seconds: 1), onTimeout: () {});
    if (!_isLanSession(session) || session.cryptoState != cryptoState) return;
    try {
      final token = base64Url.decode(data['token']?.toString() ?? '');
      if (token.length != webRtcLanTokenBytes) return;
      final tokenBytes = Uint8List.fromList(token);
      final socket = await connectWebRtcLan(
        host: data['host']?.toString() ?? '',
        port: (data['port'] as num?)?.toInt() ?? 0,
        token: tokenBytes,
        transferId: transferId,
        timeout: lanConnectTimeout,
        allowLoopback: lanAllowLoopback,
      );
      if (socket == null) {
        _logTransferState('lan_upgrade_connect_failed', transferId: transferId);
        return;
      }
      final cipher = await _newLanSocketCipher(cryptoState, tokenBytes);
      final link = WebRTCLanSendLink(
        socket: socket,
        cipher: cipher,
        transferId: transferId,
      );
      // The connection ended, or got another key, while this one was dialling.
      if (session.cryptoState != cryptoState) {
        link.close();
        return;
      }
      session.lanSend = link;
      _logTransferState('lan_upgrade_connected', transferId: transferId);
    } catch (error) {
      Zap.log('WebRTC LAN upgrade failed: $error');
    }
  }

  /// The route ICE selected decides. Until it is known, the profile stands in:
  /// it is set by this device's own discovery, never by the peer.
  bool _isLanSession(WebRTCTransferSession session) =>
      session.activeConnectionRoute == WebRTCConnectionRoute.localNetwork ||
      session.activeConnectionRoute == WebRTCConnectionRoute.unknown &&
          session.connectionProfile == WebRTCConnectionProfile.lanOptimized;

  bool _lanLinkActive(WebRTCTransferSession session) {
    final link = session.lanSend;
    return link != null && !link.fellBack;
  }

  Future<Uint8List> _buildLanFrame(
    WebRTCTransferSession session,
    WebRTCLanSendLink link, {
    required Uint8List plainChunk,
    required int chunkIndex,
    required int fileSize,
  }) {
    _throwIfNonceCounterUnsafe(chunkIndex);
    return link.cipher.encryptFrame(
      plainChunk: plainChunk,
      nonce: _generateCounterNonce(chunkIndex),
      aad: _chunkAadBytes(
        transferId: link.transferId,
        chunkIndex: chunkIndex,
        plainSize: plainChunk.length,
        fileSize: fileSize,
      ),
    );
  }

  /// Switches an upgraded transfer back onto the data channel after the socket
  /// failed. Waits for the receiver to say which frame it is missing, then
  /// re-seals everything it has not got under the channel key (the socket key's
  /// frames are not readable there) and queues it ahead of [inFlight]. Channel
  /// counters restart at that frame, which the channel key has never used.
  Future<void> _lanFallbackToChannel(
    WebRTCTransferSession session,
    List<_PendingOutgoingChunk> inFlight, {
    required String transferId,
    required int fileSize,
  }) async {
    final link = session.lanSend!;
    final next = await link.awaitFallbackNext();
    link.close();
    session.lanSend = null;
    _logTransferState('lan_upgrade_fallback',
        transferId: transferId, data: {'next': next});
    final replay = link.unackedFrom(next);
    session.outgoingChunkIndex = next;
    Future<Uint8List> reseal(Uint8List plain) => _buildOutgoingBinaryChunk(
          session,
          plainChunk: plain,
          transferId: transferId,
          fileSize: fileSize,
        );
    final rebuilt = <_PendingOutgoingChunk>[
      for (final chunk in replay)
        _PendingOutgoingChunk(
          frame: reseal(chunk.plain),
          plain: chunk.plain,
          plainLength: chunk.plain.length,
          counted: true,
        ),
    ];
    for (final pending in inFlight) {
      pending.frame.ignore();
      pending.frame = reseal(pending.plain);
      pending.lanIndex = null;
    }
    inFlight.insertAll(0, rebuilt);
  }

  /// After the last chunk: has the receiver got every socket frame? Returns
  /// true when the socket carried the whole file and is now closed.
  Future<bool> _confirmLanDelivery(WebRTCTransferSession session) async {
    final link = session.lanSend;
    if (link == null || link.fellBack) return false;
    final total = session.outgoingChunkIndex;
    _sendLanControl(session, {
      'type': 'lan_flush',
      'id': link.transferId,
      'n': total,
    });
    final delivered = await link.waitAcked(total);
    if (!delivered) return false;
    link.close();
    session.lanSend = null;
    return true;
  }
}

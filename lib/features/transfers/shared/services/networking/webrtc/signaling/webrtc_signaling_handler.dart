part of '../webrtc_manager.dart';

extension WebRTCSignalingHandler on WebRTCManager {
  bool _isValidRemoteSessionDescription(
    RTCSessionDescription description, {
    required String context,
  }) {
    final sdp = description.sdp?.trim() ?? '';
    final sdpType = description.type?.trim() ?? '';
    if (sdp.isEmpty || sdpType.isEmpty) {
      Zap.log('WebRTC: Rejecting $context with empty or missing SDP');
      _logTransferState('remote_description_rejected_invalid_sdp', data: {
        'context': context,
        'sdpType': sdpType,
        'hasSdp': sdp.isNotEmpty,
      });
      return false;
    }

    return true;
  }

  Future<void> _handleOffer(
    RTCSessionDescription offer, {
    String? transferSessionId,
    Future<bool>? validationFuture,
  }) async {
    final sessionId = transferSessionId ?? _activeTransferSessionId;
    final session =
        sessionId == null ? _session : _resolveSessionForTransfer(sessionId);
    if (sessionId != null) _throwIfTransferCancelled(sessionId);
    final queuedCandidatesBeforeReset =
        WebRTCIncomingCandidateRouter.snapshotQueuedCandidates(
      session.queuedCandidates,
    );
    _logTransferState('offer_handling_started', transferId: sessionId, data: {
      'sdpType': offer.type,
    });
    final existingPeer = session.peerConnection;
    final reuseOpenChannel = existingPeer != null &&
        session.dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen &&
        existingPeer.connectionState !=
            RTCPeerConnectionState.RTCPeerConnectionStateClosed &&
        existingPeer.connectionState !=
            RTCPeerConnectionState.RTCPeerConnectionStateFailed;
    if (!await _prepareOfferRenegotiation(
      session,
      sessionId,
      offer,
      existingPeer: existingPeer,
      reuseOpenChannel: reuseOpenChannel,
      validationFuture: validationFuture,
    )) {
      return;
    }
    if (sessionId != null) _throwIfTransferCancelled(sessionId);
    final peerConnection = await _peerConnectionForOffer(
      session,
      sessionId,
      existingPeer: existingPeer,
      reuseOpenChannel: reuseOpenChannel,
      queuedCandidatesBeforeReset: queuedCandidatesBeforeReset,
    );
    if (!await _offerStillValid(
      session,
      sessionId,
      offer,
      peerConnection,
      validationFuture: validationFuture,
    )) {
      return;
    }
    await _answerOffer(session, sessionId, offer, peerConnection);
  }

  /// Renegotiates over the open channel, or resets the artifacts and
  /// refreshes TURN for a fresh peer. False when the offer must be dropped.
  Future<bool> _prepareOfferRenegotiation(
    WebRTCTransferSession session,
    String? sessionId,
    RTCSessionDescription offer, {
    required RTCPeerConnection? existingPeer,
    required bool reuseOpenChannel,
    required Future<bool>? validationFuture,
  }) async {
    if (reuseOpenChannel) {
      // An ICE-restart offer renegotiates the existing SCTP association. Closing
      // its peer here interrupts active file writes and discards their crypto
      // counters, even when the sender keeps its data channel connected.
      if (!_isValidRemoteSessionDescription(offer, context: 'restart_offer')) {
        return false;
      }
      if (validationFuture != null && !await validationFuture) return false;
      if (!identical(session.peerConnection, existingPeer)) return false;
      _logTransferState('offer_reuses_open_data_channel',
          transferId: sessionId);
    } else {
      _resetConnectionArtifacts(
        reason: 'handle_offer',
        preserveTransferSlot: true,
        preserveSignalingContext: true,
        targetTransferSessionId: sessionId,
      );
      final routingMode =
          GetStorage().read<String>('connection_routing_mode') ?? 'automatic';
      await _refreshTurnForConnection(
          forceRelay: false, routingMode: routingMode);
    }
    return true;
  }

  /// The open peer for an ICE restart, or a new one wired to this session.
  Future<RTCPeerConnection> _peerConnectionForOffer(
    WebRTCTransferSession session,
    String? sessionId, {
    required RTCPeerConnection? existingPeer,
    required bool reuseOpenChannel,
    required List<RTCIceCandidate> queuedCandidatesBeforeReset,
  }) async {
    final config =
        _buildRtcConfiguration(connectionProfile: session.connectionProfile);
    final peerConnection = reuseOpenChannel
        ? existingPeer!
        : await _takeOrCreatePeerConnection(config);
    session.peerConnection = peerConnection;
    if (!reuseOpenChannel) {
      _clearSessionConnectionSnapshot(session);
      _logTransferState('peer_connection_created_for_offer',
          transferId: sessionId,
          data: {
            'profile': session.connectionProfile.name,
            'policy': config['iceTransportPolicy'],
            'pool': config['iceCandidatePoolSize']
          });
      _bindPeerConnectionHandlers(transferSessionId: sessionId);

      if (session.remoteSupportsNegotiatedDataChannel) {
        final dcInit = RTCDataChannelInit()
          ..negotiated = true
          ..id = 0
          ..ordered = true;
        final dataChannel =
            await peerConnection.createDataChannel('fileTransfer', dcInit);
        session.dataChannel = dataChannel;
        _setupDataChannel(dataChannel, transferSessionId: sessionId);
      }
      if (queuedCandidatesBeforeReset.isNotEmpty) {
        WebRTCIncomingCandidateRouter.restoreQueuedCandidates(
            session.queuedCandidates, queuedCandidatesBeforeReset);
        _logTransferState('candidate_queue_restored_after_offer_reset',
            transferId: sessionId,
            data: {'restoredCount': queuedCandidatesBeforeReset.length});
      }
    }
    return peerConnection;
  }

  /// Checks that the peer is still current and that neither the SDP nor the
  /// sender's session is invalid. False when the offer must be dropped.
  Future<bool> _offerStillValid(
    WebRTCTransferSession session,
    String? sessionId,
    RTCSessionDescription offer,
    RTCPeerConnection peerConnection, {
    required Future<bool>? validationFuture,
  }) async {
    if (!identical(session.peerConnection, peerConnection)) {
      Zap.log('WebRTC: Offer handling aborted because peer connection changed');
      _logTransferState('offer_handling_aborted_stale_peer',
          transferId: sessionId);
      unawaited(peerConnection.close());
      return false;
    }

    if (!_isValidRemoteSessionDescription(offer, context: 'offer')) {
      _resetConnectionArtifacts(
        reason: 'offer_rejected_invalid_sdp',
        preserveTransferSlot: true,
        preserveSignalingContext: true,
        targetTransferSessionId: sessionId,
      );
      return false;
    }

    // Validation runs while the peer is being built, but nothing from an
    // unverified sender is applied: its offer and queued candidates would
    // start connectivity checks toward addresses it chose.
    if (validationFuture != null && !await validationFuture) {
      Zap.log('WebRTC: Session validation failed; ignoring offer');
      _resetConnectionArtifacts(
        reason: 'invalid_session_rejected',
        preserveTransferSlot: true,
        preserveSignalingContext: true,
        targetTransferSessionId: sessionId,
      );
      unawaited(peerConnection.close());
      return false;
    }
    if (!identical(session.peerConnection, peerConnection)) {
      unawaited(peerConnection.close());
      return false;
    }
    return true;
  }

  Future<void> _answerOffer(
    WebRTCTransferSession session,
    String? sessionId,
    RTCSessionDescription offer,
    RTCPeerConnection peerConnection,
  ) async {
    await peerConnection.setRemoteDescription(offer);
    if (sessionId != null) {
      _throwIfTransferCancelled(sessionId);
    }
    _logTransferState('remote_description_set', transferId: sessionId, data: {
      'sdpType': offer.type,
    });
    await _flushCandidateQueue(transferSessionId: sessionId);
    if (!identical(session.peerConnection, peerConnection)) {
      Zap.log(
          'WebRTC: Offer handling aborted after remote description because peer changed');
      _logTransferState('offer_handling_aborted_after_remote_description',
          transferId: sessionId,
          data: {
            'sdpType': offer.type,
          });
      unawaited(peerConnection.close());
      return;
    }

    final answer = await peerConnection.createAnswer();
    await peerConnection.setLocalDescription(answer);
    if (sessionId != null) {
      _throwIfTransferCancelled(sessionId);
    }
    _logTransferState('answer_created', transferId: sessionId, data: {
      'sdpType': answer.type,
    });

    if (_myDeviceId != null &&
        session.remoteDeviceId != null &&
        session.remoteUserId != null &&
        sessionId != null) {
      await _signaling?.sendAnswer(
        session.remoteUserId!,
        session.remoteDeviceId!,
        _myDeviceId!,
        sessionId,
        WebRTCAnswerSignal(
          senderId: _signaling?.userId ?? '',
          senderDeviceId: _myDeviceId!,
          transferId: sessionId,
          timestamp: DateTime.now().millisecondsSinceEpoch,
          sdp: answer.sdp ?? '',
          sdpType: answer.type ?? 'answer',
          supportsCandidateBatching: webRtcSupportsCandidateBatching,
          supportsNegotiatedDc: webRtcSupportsNegotiatedDataChannel,
          transferFeatures:
              parseWebRtcTransferFeatures(webRtcLocalTransferFeatures),
        ),
      );
      _logTransferState('answer_sent', transferId: sessionId);
    }
  }

  Future<void> _handleAnswer(
    RTCSessionDescription answer, {
    String? transferSessionId,
  }) async {
    final sessionId = transferSessionId ?? _activeTransferSessionId;
    if (sessionId != null) _throwIfTransferCancelled(sessionId);
    final session =
        sessionId == null ? _session : _sessionStore.sessionFor(sessionId);
    final peerConnection = session?.peerConnection;
    if (session == null || peerConnection == null) {
      _logTransferState('answer_ignored_missing_session',
          transferId: sessionId);
      return;
    }

    final existing = await peerConnection.getRemoteDescription();
    if (existing != null) {
      Zap.log('WebRTC: Ignoring duplicate answer (already in stable state)');
      _logTransferState('answer_ignored_duplicate',
          transferId: sessionId, data: {'existingType': existing.type});
      return;
    }

    if (!_isValidRemoteSessionDescription(answer, context: 'answer')) {
      return;
    }

    await peerConnection.setRemoteDescription(answer);
    _logTransferState('answer_applied', transferId: sessionId, data: {
      'sdpType': answer.type,
    });
    await _flushCandidateQueue(transferSessionId: sessionId);
  }
}

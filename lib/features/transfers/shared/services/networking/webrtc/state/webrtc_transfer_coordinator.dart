part of '../webrtc_manager.dart';

extension WebRTCTransferCoordinator on WebRTCManager {
  WebRTCTransferSession _resolveSessionForTransfer(
    String transferId, {
    bool activate = false,
  }) {
    final session = _sessionStore.ensureSession(transferId);
    session.activeTransferSessionId = transferId;
    if (activate) {
      _activeTransferSessionId = transferId;
    }
    return session;
  }

  bool _hasPendingOfferTransfer(String transferId) {
    final direct = _sessionStore.sessionFor(transferId);
    if (direct != null) {
      return direct.pendingOfferTransferIds.contains(transferId);
    }

    for (final sessionKey in _sessionStore.sessionKeys) {
      final session = _sessionStore.sessionFor(sessionKey);
      if (session != null &&
          session.pendingOfferTransferIds.contains(transferId)) {
        return true;
      }
    }
    return false;
  }

  void _dropInactiveSessionsExcept(String transferId) {
    _activeTransferSessionId = transferId;
  }

  Future<void> _handleIncomingOfferSignal(WebRTCOfferSignal data) async {
    Zap.log('WebRTC: Received offer for transfer signaling');
    final transferId = data.transferId;
    final session = _resolveSessionForTransfer(transferId);
    if (_sessionCancelMatches(session, transferId: transferId)) {
      _logTransferState('offer_ignored_cancelled', transferId: transferId);
      return;
    }
    final hasOpenChannel =
        session.dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen;
    if (hasOpenChannel &&
        (session.remoteDeviceId != data.senderDeviceId ||
            session.remoteUserId != data.senderId)) {
      _logTransferState('offer_ignored_peer_mismatch', transferId: transferId);
      return;
    }
    if (!hasOpenChannel) session.isInitiator = false;
    session.remoteDeviceId = data.senderDeviceId;
    session.remoteUserId = data.senderId;
    session.remoteSupportsCandidateBatching = data.supportsCandidateBatching;
    session.remoteSupportsNegotiatedDataChannel = data.supportsNegotiatedDc;
    session.remoteTransferFeatures = data.transferFeatures;
    _preferLanProfileForDiscoveredSender(session, data);

    if (session.lastReceivedOfferSdp == data.sdp) {
      Zap.log('WebRTC: Duplicate offer for session, ignoring');
      _logTransferState('offer_ignored_duplicate',
          transferId: transferId,
          data: {
            'sessionId': transferId,
          });
      return;
    }

    _markPendingOfferTransfer(transferId);
    _logTransferState('offer_received', transferId: transferId, data: {
      'senderDeviceId': session.remoteDeviceId,
      'senderUserId': session.remoteUserId,
      'supportsCandidateBatching': session.remoteSupportsCandidateBatching,
    });
    // Run TURN pre-warm immediately — it has no dependency on validation.
    unawaited(_refreshTurnConfiguration().catchError((_) {}));

    final validationFuture = _validateOfferWithRetries(session, transferId);

    // Activating a session drops every other inactive one, so a sender that
    // has not been validated must never get this far.
    if (!await validationFuture) return;
    if (_refuseCrowdingOffer(session, transferId)) return;
    // Taken before anything is awaited, so offers handled at the same time
    // are counted against each other.
    session.offerSetupsInProgress += 1;
    try {
      _activateTransferSession(transferId);
      _watchIdleIncomingSession(session, transferId);
      session.lastReceivedOfferSdp = data.sdp;
      final offer = RTCSessionDescription(data.sdp, data.sdpType);
      await _handleOffer(
        offer,
        transferSessionId: transferId,
        validationFuture: validationFuture,
      );
    } finally {
      session.offerSetupsInProgress -= 1;
    }
  }

  void _preferLanProfileForDiscoveredSender(
    WebRTCTransferSession session,
    WebRTCOfferSignal data,
  ) {
    if (!ConnectionPreferences().privacyRelay &&
        Zap.isRegistered<LanDiscoveryService>() &&
        Zap.find<LanDiscoveryService>().resolvedEndpointForDevice(
              data.senderId,
              data.senderDeviceId,
            ) !=
            null) {
      session.connectionProfile = WebRTCConnectionProfile.lanOptimized;
    }
  }

  Future<bool> _validateOfferWithRetries(
    WebRTCTransferSession session,
    String transferId,
  ) async {
    const maxAttempts = 3;
    const retryDelay = Duration(milliseconds: 300);
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final isValid = await _validateSession(
        senderUid: session.remoteUserId!,
        transferId: transferId,
        recipientDeviceId: _myDeviceId,
        senderDeviceIdFromSignal: session.remoteDeviceId,
      );
      if (isValid) return true;
      if (attempt < maxAttempts - 1) {
        _logTransferState('session_validation_retrying',
            transferId: transferId, data: {'attempt': attempt + 1});
        await Future<void>.delayed(retryDelay);
      }
    }
    Zap.log('WebRTC: Invalid session for offer after retries, ignoring');
    _clearPendingOfferTransfer(transferId, reason: 'invalid_session_rejected');
    _logTransferState('offer_rejected_invalid_session', transferId: transferId);
    _forgetUnusedSession(transferId);
    return false;
  }

  Future<void> _handleIncomingAnswerSignal(WebRTCAnswerSignal data) async {
    Zap.log('WebRTC: Received answer');
    final transferId = data.transferId;
    final session = _sessionStore.sessionFor(transferId);
    if (session != null &&
        _sessionCancelMatches(session, transferId: transferId)) {
      _logTransferState('answer_ignored_cancelled', transferId: transferId);
      return;
    }
    if (session?.peerConnection == null) {
      Zap.log('WebRTC: Answer received for unknown session, ignoring');
      _logTransferState('answer_mismatch', transferId: transferId, data: {
        'activeSessionId': _activeTransferSessionId,
      });
      return;
    }

    session!.remoteSupportsCandidateBatching = data.supportsCandidateBatching;
    session.remoteSupportsNegotiatedDataChannel = data.supportsNegotiatedDc;
    session.remoteTransferFeatures = data.transferFeatures;
    _logTransferState('answer_received', transferId: transferId);
    final answer = RTCSessionDescription(data.sdp, data.sdpType);
    await _handleAnswer(answer, transferSessionId: transferId);
  }

  Future<void> _handleIncomingIceCandidateSignal(
      WebRTCIceCandidateSignal data) async {
    final transferId = data.transferId;
    final candidate = RTCIceCandidate(
      data.candidate,
      data.sdpMid,
      data.sdpMLineIndex,
    );

    final session = _sessionStore.sessionFor(transferId);
    if (session != null &&
        _sessionCancelMatches(session, transferId: transferId)) {
      _logTransferState('candidate_ignored_cancelled', transferId: transferId);
      return;
    }
    final disposition = WebRTCIncomingCandidateRouter.decide(
      WebRTCIncomingCandidateState(
        transferId: transferId,
        isActiveSession: _activeTransferSessionId == transferId,
        hasPendingOfferTransfer: _hasPendingOfferTransfer(transferId),
        sessionHasPeerConnection: session?.peerConnection != null,
        isInitiator: session?.isInitiator ?? false,
        hasActiveTransferAdmission: hasActiveTransferAdmission,
      ),
    );

    switch (disposition) {
      case WebRTCIncomingCandidateDisposition.bufferPendingOffer:
        Zap.log(
            'WebRTC: Candidate arrived before session activation, buffering');
        _bufferPreSessionCandidate(
          transferId,
          candidate,
          stage: 'candidate_buffered_pending_offer',
        );
        return;
      case WebRTCIncomingCandidateDisposition.queueActiveSession:
      case WebRTCIncomingCandidateDisposition.applyNow:
        _logTransferState('candidate_received', transferId: transferId, data: {
          'candidateType':
              RegExp(r'typ (\w+)').firstMatch(data.candidate)?.group(1) ??
                  'unknown',
          'candidateProtocol': RegExp(r'candidate:\S+ \d+ (\w+)')
                  .firstMatch(data.candidate)
                  ?.group(1)
                  ?.toLowerCase() ??
              'unknown',
          'disposition': disposition.name,
        });
        await _handleRemoteCandidate(
          candidate,
          transferSessionId: transferId,
        );
        return;
      case WebRTCIncomingCandidateDisposition.queuePreValidation:
        Zap.log('WebRTC: Candidate arrived before offer validation, buffering');
        _bufferPreSessionCandidate(
          transferId,
          candidate,
          stage: 'candidate_buffered_pre_validation',
        );
        return;
      case WebRTCIncomingCandidateDisposition.ignoreMismatch:
        Zap.log('WebRTC: Candidate transferId mismatch, ignoring');
        _logTransferState('candidate_mismatch', transferId: transferId, data: {
          'activeSessionId': _activeTransferSessionId,
        });
        return;
    }
  }
}

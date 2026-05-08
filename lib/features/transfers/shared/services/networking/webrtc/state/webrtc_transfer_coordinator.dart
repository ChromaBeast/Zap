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
    AppResources.log('WebRTC: Received offer for transfer signaling');
    final transferId = data.transferId;
    final session = _resolveSessionForTransfer(transferId);
    if (_sessionCancelMatches(session, transferId: transferId)) {
      _logTransferState('offer_ignored_cancelled', transferId: transferId);
      return;
    }
    session.isInitiator = false;
    session.remoteDeviceId = data.senderDeviceId;
    session.remoteUserId = data.senderId;
    session.remoteSupportsCandidateBatching = data.supportsCandidateBatching;

    if (session.lastReceivedOfferSdp == data.sdp) {
      AppResources.log('WebRTC: Duplicate offer for session, ignoring');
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
    final isValid = await _validateSession(
      senderUid: session.remoteUserId!,
      transferId: transferId,
      recipientDeviceId: _myDeviceId,
      senderDeviceIdFromSignal: session.remoteDeviceId,
    );
    if (!isValid) {
      AppResources.log('WebRTC: Invalid session for offer, ignoring');
      _clearPendingOfferTransfer(transferId,
          reason: 'invalid_session_rejected');
      _logTransferState('offer_rejected_invalid_session',
          transferId: transferId);
      return;
    }

    _activateTransferSession(transferId);
    session.lastReceivedOfferSdp = data.sdp;
    final offer = RTCSessionDescription(data.sdp, data.sdpType);
    await _handleOffer(offer, transferSessionId: transferId);
  }

  Future<void> _handleIncomingAnswerSignal(WebRTCAnswerSignal data) async {
    AppResources.log('WebRTC: Received answer');
    final transferId = data.transferId;
    final session = _sessionStore.sessionFor(transferId);
    if (session != null &&
        _sessionCancelMatches(session, transferId: transferId)) {
      _logTransferState('answer_ignored_cancelled', transferId: transferId);
      return;
    }
    if (session?.peerConnection == null) {
      AppResources.log('WebRTC: Answer received for unknown session, ignoring');
      _logTransferState('answer_mismatch', transferId: transferId, data: {
        'activeSessionId': _activeTransferSessionId,
      });
      return;
    }

    session!.remoteSupportsCandidateBatching = data.supportsCandidateBatching;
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
        AppResources.log(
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
          'candidateType': RegExp(r'typ ([a-zA-Z0-9]+)')
                  .firstMatch(data.candidate)
                  ?.group(1) ??
              'unknown',
          'candidateProtocol': RegExp(r'candidate:\S+ \d+ ([a-zA-Z0-9]+) \d+')
                  .firstMatch(data.candidate)
                  ?.group(1)
                  ?.toLowerCase() ??
              'unknown',
          'candidateAddress':
              RegExp(r'candidate:\S+ \d+ \S+ \d+ (\S+) \d+ typ \S+')
                  .firstMatch(data.candidate)
                  ?.group(1),
          'candidateRelatedAddress':
              RegExp(r'raddr (\S+)').firstMatch(data.candidate)?.group(1),
          'disposition': disposition.name,
        });
        await _handleRemoteCandidate(
          candidate,
          transferSessionId: transferId,
        );
        return;
      case WebRTCIncomingCandidateDisposition.queuePreValidation:
        AppResources.log('WebRTC: Candidate arrived before offer validation, buffering');
        _bufferPreSessionCandidate(
          transferId,
          candidate,
          stage: 'candidate_buffered_pre_validation',
        );
        return;
      case WebRTCIncomingCandidateDisposition.ignoreMismatch:
        AppResources.log('WebRTC: Candidate transferId mismatch, ignoring');
        _logTransferState('candidate_mismatch', transferId: transferId, data: {
          'activeSessionId': _activeTransferSessionId,
        });
        return;
    }
  }
}

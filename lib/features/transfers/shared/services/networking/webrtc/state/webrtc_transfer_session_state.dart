part of '../webrtc_manager.dart';

/// Sessions kept only because candidates arrived ahead of their offer.
const int _maxCandidateOnlySessions = 16;

/// How long an incoming connection may stay open without a file being offered.
/// Generous, because older senders hash a large file before announcing it.
const Duration _idleIncomingLimit = Duration(minutes: 5);

extension WebRTCTransferSessionState on WebRTCManager {
  /// Refuses an offer that would let one peer use up the shared session pool.
  ///
  /// The user's own devices (same account) and senders with an accepted
  /// request are always let through. Anyone else may hold one place less than
  /// the limit, so the user can still start a transfer, and none once the
  /// pool is full.
  bool _refuseCrowdingOffer(WebRTCTransferSession session, String transferId) {
    final senderUid = session.remoteUserId;
    if (senderUid == null ||
        _sessionHasLiveArtifacts(session) ||
        session.offerSetupsInProgress > 0 ||
        _incomingApprovals.hasSender(senderUid) ||
        !_shouldUseAppLayerEncryption(session)) {
      return false;
    }
    final fromSender = _liveTransferSessionIds()
        .map(_sessionStore.sessionFor)
        .where((live) =>
            live != null && !live.isInitiator && live.remoteUserId == senderUid)
        .length;
    final allowance = maxConcurrentTransferSessions > 2
        ? maxConcurrentTransferSessions - 1
        : 1;
    if (fromSender < allowance && !hasConflictingSession(transferId)) {
      return false;
    }
    Zap.log('WebRTC: Too many connections, refusing an incoming offer');
    _clearPendingOfferTransfer(transferId, reason: 'too_many_sessions');
    _logTransferState('offer_refused_session_limit',
        transferId: transferId, data: {'liveFromSender': fromSender});
    _forgetUnusedSession(transferId);
    return true;
  }

  /// Closes an incoming connection on which no file was ever offered, so an
  /// idle peer does not keep a place in the pool.
  void _watchIdleIncomingSession(
    WebRTCTransferSession session,
    String transferId,
  ) {
    if (session.isInitiator) {
      session.idleIncomingTimer?.cancel();
      return;
    }
    // Repeating the offer does not buy more time.
    if (session.idleIncomingTimer?.isActive ?? false) return;
    session.idleIncomingTimer = Timer(_idleIncomingLimit, () {
      session.idleIncomingTimer = null;
      if (!identical(_sessionStore.sessionFor(transferId), session) ||
          session.incomingTransferId != null ||
          session.outgoingTransferId != null ||
          session.hostedFile != null ||
          session.outgoingStartedAt != null) {
        return;
      }
      _logTransferState('incoming_session_idle_closed', transferId: transferId);
      _resetConnectionArtifacts(
        reason: 'incoming_session_idle',
        preserveTransferSlot: false,
        targetTransferSessionId: transferId,
      );
    });
  }

  /// Drops a session that never got past signaling.
  void _forgetUnusedSession(String transferId) {
    final session = _sessionStore.sessionFor(transferId);
    if (session == null ||
        _sessionHasLiveArtifacts(session) ||
        session.offerSetupsInProgress > 0 ||
        session.pendingOfferTransferIds.isNotEmpty ||
        session.outgoingTransferId != null ||
        _sessionStore.currentSessionKey == transferId ||
        _admissionRegistry.admissionForTransferId(transferId) != null) {
      return;
    }
    _sessionStore.removeSession(transferId);
  }

  /// Makes room for one more session that only holds early candidates. The
  /// oldest goes first: an offer normally follows within moments.
  void _trimCandidateOnlySessions() {
    final waiting = _sessionStore.entries
        .where((entry) =>
            entry.value.preSessionCandidates.isNotEmpty &&
            entry.value.pendingOfferTransferIds.isEmpty &&
            entry.value.remoteUserId == null &&
            entry.value.peerConnection == null)
        .map((entry) => entry.key)
        .toList(growable: false);
    final excess = waiting.length - _maxCandidateOnlySessions + 1;
    for (final transferId in waiting.take(excess < 0 ? 0 : excess)) {
      _logTransferState('pre_session_candidates_evicted',
          transferId: transferId);
      _forgetUnusedSession(transferId);
    }
  }

  void _markPendingOfferTransfer(String transferId) {
    final session = _resolveSessionForTransfer(transferId);
    session.pendingOfferTransferIds.add(transferId);
    _logTransferState('offer_pending_validation', transferId: transferId);
  }

  void _clearPendingOfferTransfer(String transferId, {String? reason}) {
    final session = _sessionStore.sessionFor(transferId);
    session?.pendingOfferTransferIds.remove(transferId);
    final removed = session?.preSessionCandidates.remove(transferId);
    if ((removed?.isNotEmpty ?? false) || reason != null) {
      _logTransferState('pre_session_candidates_cleared',
          transferId: transferId,
          data: {
            'clearedCount': removed?.length ?? 0,
            if (reason != null) 'reason': reason,
          });
    }
  }

  void _bufferPreSessionCandidate(String transferId, RTCIceCandidate candidate,
      {required String stage}) {
    if (_sessionStore.sessionFor(transferId) == null) {
      _trimCandidateOnlySessions();
    }
    final session = _resolveSessionForTransfer(transferId);
    final buffered = session.preSessionCandidates.putIfAbsent(
      transferId,
      () => <RTCIceCandidate>[],
    );
    if (buffered.length >=
        WebRTCSignalingHandlerCandidates._maxQueuedCandidates) {
      _logTransferState('candidate_queue_limit_exceeded',
          transferId: transferId, data: {'reason': stage});
      return;
    }
    buffered.add(candidate);
    _logTransferState(stage, transferId: transferId, data: {
      'candidateType': _candidateType(candidate),
      'bufferedCount': buffered.length,
      'activeSessionId': _activeTransferSessionId,
    });
  }

  void _activateTransferSession(String transferId) {
    final session = _resolveSessionForTransfer(transferId, activate: true);
    session.pendingOfferTransferIds.remove(transferId);

    final promoted = session.preSessionCandidates.remove(transferId);
    if (promoted != null && promoted.isNotEmpty) {
      final room = WebRTCSignalingHandlerCandidates._maxQueuedCandidates -
          _queuedCandidates.length;
      _queuedCandidates.addAll(promoted.take(room < 0 ? 0 : room));
      _logTransferState('pre_session_candidates_promoted',
          transferId: transferId,
          data: {
            'promotedCount': promoted.length,
            'queuedCount': _queuedCandidates.length,
          });
    }

    _dropInactiveSessionsExcept(transferId);
  }
}

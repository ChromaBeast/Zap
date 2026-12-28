part of '../webrtc_manager.dart';

extension WebRTCTransferSlot on WebRTCManager {
  bool _sessionHasLiveArtifacts(WebRTCTransferSession? session) {
    if (session == null) return false;
    final peerState = session.peerConnection?.connectionState;
    final iceState = session.peerConnection?.iceConnectionState;
    final dataState = session.dataChannel?.state;

    final livePeer = session.peerConnection != null &&
        peerState != RTCPeerConnectionState.RTCPeerConnectionStateFailed &&
        peerState != RTCPeerConnectionState.RTCPeerConnectionStateClosed &&
        iceState != RTCIceConnectionState.RTCIceConnectionStateFailed &&
        iceState != RTCIceConnectionState.RTCIceConnectionStateClosed;
    final liveChannel = session.dataChannel != null &&
        dataState != RTCDataChannelState.RTCDataChannelClosed;
    return livePeer || liveChannel;
  }

  bool _sessionHasBufferedArtifacts(WebRTCTransferSession? session) {
    if (session == null) return false;
    return session.activeTransferSessionId != null ||
        session.bufferedIncomingRequest != null ||
        session.incomingTransferId != null ||
        session.pendingOfferTransferIds.isNotEmpty ||
        session.queuedCandidates.isNotEmpty ||
        session.preSessionCandidates.isNotEmpty ||
        session.transferAcceptanceCompleter != null;
  }

  WebRTCTransferAdmission? _admissionFor({
    String? context,
    String? transferId,
  }) {
    if (context != null) {
      return _admissionRegistry.admissionForContext(context);
    }
    if (transferId != null) {
      return _admissionRegistry.admissionForTransferId(transferId);
    }
    return activeTransferAdmission;
  }

  Iterable<String> _liveTransferSessionIds() sync* {
    for (final entry in _sessionStore.entries) {
      if (_sessionHasLiveArtifacts(entry.value) ||
          entry.value.offerSetupsInProgress > 0) {
        yield entry.key;
      }
    }
  }

  String? _blockingTransferSessionId(String transferId) {
    for (final sessionId in _liveTransferSessionIds()) {
      if (sessionId != transferId) {
        return sessionId;
      }
    }
    return null;
  }

  String? _fallbackTransferSessionId({String? excludingTransferId}) {
    for (final admission in activeTransferAdmissions) {
      final transferId = admission.transferId;
      if (transferId != null &&
          transferId != excludingTransferId &&
          _sessionStore.sessionFor(transferId) != null) {
        return transferId;
      }
    }
    for (final sessionId in _sessionStore.sessionKeys) {
      if (sessionId != excludingTransferId) {
        return sessionId;
      }
    }
    return null;
  }

  bool _recoverStaleTransferAdmissions(String requestedContext) {
    final staleAdmissions = activeTransferAdmissions.where((admission) {
      final transferId = admission.transferId;
      if (transferId == null || transferId.isEmpty) {
        return false;
      }
      final session = _sessionStore.sessionFor(transferId);
      if (session == null) {
        return false;
      }
      return !_sessionHasLiveArtifacts(session) &&
          !_sessionHasBufferedArtifacts(session);
    }).toList(growable: false);
    if (staleAdmissions.isEmpty) return false;

    for (final admission in staleAdmissions) {
      final transferId = admission.transferId;
      _admissionRegistry.removeByContext(admission.context);
      if (transferId != null) {
        _sessionStore.removeSession(transferId);
      }
    }

    _logTransferState('transfer_admission_recovered_stale', data: {
      'requestedContext': requestedContext,
      'recoveredCount': staleAdmissions.length,
      'recoveredContexts':
          staleAdmissions.map((admission) => admission.context).toList(),
      'recoveredTransferIds':
          staleAdmissions.map((admission) => admission.transferId).toList(),
    });
    return true;
  }

  bool tryAcquireTransferAdmission(WebRTCTransferAdmission admission) {
    if (hasActiveTransferAdmission) {
      _recoverStaleTransferAdmissions(admission.context);
    }
    final decision = _admissionPolicy.canAcquire(
      active: activeTransferAdmissions,
      requested: admission,
    );
    if (!decision.allowed) {
      final activeAdmission = activeTransferAdmission;
      _logTransferState('transfer_admission_busy', data: {
        'requestedContext': admission.context,
        'requestedKind': admission.kind.name,
        'requestedTransferId': admission.transferId,
        'activeContext': activeAdmission?.context,
        'activeKind': activeAdmission?.kind.name,
        'activeTransferId': activeAdmission?.transferId,
        'activeAdmissionCount': activeTransferAdmissions.length,
        'policyReason': decision.reason,
        'maxConcurrentTransferSessions': maxConcurrentTransferSessions,
      });
      return false;
    }
    _admissionRegistry.add(admission);
    _logTransferState('transfer_admission_acquired', data: {
      'context': admission.context,
      'kind': admission.kind.name,
      'transferId': admission.transferId,
      'activeAdmissionCount': activeTransferAdmissions.length,
      'maxConcurrentTransferSessions': maxConcurrentTransferSessions,
    });
    return true;
  }

  bool tryAcquireTransferSlot(String context) {
    return tryAcquireTransferAdmission(WebRTCTransferAdmission(
      context: context,
      kind: WebRTCTransferAdmissionKind.unknown,
    ));
  }

  void releaseTransferAdmission({
    String? reason,
    String? context,
    String? transferId,
  }) {
    final previousAdmission = _admissionFor(
      context: context,
      transferId: transferId,
    );
    if (previousAdmission == null) return;

    final previousContext = previousAdmission.context;
    final previousKind = previousAdmission.kind.name;
    final previousTransferId = previousAdmission.transferId;
    final targetSession = previousTransferId == null
        ? null
        : _sessionStore.sessionFor(previousTransferId);
    final peerState = targetSession?.peerConnection?.connectionState;
    final iceState = targetSession?.peerConnection?.iceConnectionState;
    final dataState = targetSession?.dataChannel?.state;
    final hasLingeringArtifacts = _sessionHasLiveArtifacts(targetSession) ||
        _sessionHasBufferedArtifacts(targetSession);

    if (previousTransferId != null && hasLingeringArtifacts) {
      _resetConnectionArtifacts(
        reason: reason == null
            ? 'release_transfer_admission'
            : 'release_transfer_admission_$reason',
        preserveTransferSlot: false,
        targetTransferSessionId: previousTransferId,
      );
    } else {
      _admissionRegistry.removeByContext(previousContext);
      if (previousTransferId != null) {
        _sessionStore.removeSession(previousTransferId);
      }
      if (_activeTransferSessionId == previousTransferId) {
        _activeTransferSessionId =
            _fallbackTransferSessionId(excludingTransferId: previousTransferId);
      }
    }

    _logTransferState('transfer_admission_released', data: {
      'previousContext': previousContext,
      'previousKind': previousKind,
      'previousTransferId': previousTransferId,
      if (reason != null) 'reason': reason,
      'activeAdmissionCount': activeTransferAdmissions.length,
      'peerState': peerState?.toString(),
      'iceState': iceState?.toString(),
      'dataState': dataState?.toString(),
    });
  }

  void releaseTransferSlot({String? reason}) {
    releaseTransferAdmission(reason: reason);
  }

  bool hasConflictingSession(String transferId) {
    final maxSessions = maxConcurrentTransferSessions;
    if (maxSessions <= 0) return false;
    final requestedSession = _sessionStore.sessionFor(transferId);
    if (_sessionHasLiveArtifacts(requestedSession) ||
        (requestedSession?.offerSetupsInProgress ?? 0) > 0) {
      return false;
    }
    return _liveTransferSessionIds().length >= maxSessions;
  }
}

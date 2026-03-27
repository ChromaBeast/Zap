part of '../webrtc_manager.dart';

extension WebRTCTransferSlot on WebRTCManager {
  bool _recoverStaleTransferAdmission(String requestedContext) {
    final activeAdmission = activeTransferAdmission;
    if (activeAdmission == null) return false;

    final peerState = _peerConnection?.connectionState;
    final iceState = _peerConnection?.iceConnectionState;
    final dataState = _dataChannel?.state;

    final peerInactive = _peerConnection == null ||
        peerState == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
        peerState == RTCPeerConnectionState.RTCPeerConnectionStateClosed ||
        iceState == RTCIceConnectionState.RTCIceConnectionStateFailed ||
        iceState == RTCIceConnectionState.RTCIceConnectionStateClosed;
    final dataInactive = _dataChannel == null ||
        dataState == RTCDataChannelState.RTCDataChannelClosed;
    if (!peerInactive || !dataInactive) return false;

    _resetConnectionArtifacts(
      reason: 'recover_stale_admission',
      preserveTransferSlot: false,
    );
    _logTransferState('transfer_admission_recovered_stale', data: {
      'requestedContext': requestedContext,
      'previousContext': activeAdmission.context,
      'previousKind': activeAdmission.kind.name,
      'previousTransferId': activeAdmission.transferId,
      'peerState': peerState?.toString(),
      'iceState': iceState?.toString(),
      'dataState': dataState?.toString(),
    });
    return true;
  }

  bool tryAcquireTransferAdmission(WebRTCTransferAdmission admission) {
    if (hasActiveTransferAdmission) {
      _recoverStaleTransferAdmission(admission.context);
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
      });
      return false;
    }
    _admissionRegistry.add(admission);
    _logTransferState('transfer_admission_acquired', data: {
      'context': admission.context,
      'kind': admission.kind.name,
      'transferId': admission.transferId,
      'activeAdmissionCount': activeTransferAdmissions.length,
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
    final previousAdmission = context != null
        ? activeTransferAdmissions
            .where((admission) => admission.context == context)
            .cast<WebRTCTransferAdmission?>()
            .firstWhere((admission) => admission != null, orElse: () => null)
        : transferId != null
            ? activeTransferAdmissions
                .where((admission) => admission.transferId == transferId)
                .cast<WebRTCTransferAdmission?>()
                .firstWhere((admission) => admission != null,
                    orElse: () => null)
            : activeTransferAdmission;
    if (previousAdmission == null) return;
    final previousContext = previousAdmission.context;
    final previousKind = previousAdmission.kind.name;
    final previousTransferId = previousAdmission.transferId;
    final peerState = _peerConnection?.connectionState;
    final iceState = _peerConnection?.iceConnectionState;
    final dataState = _dataChannel?.state;
    final hasLingeringArtifacts = _peerConnection != null ||
        _dataChannel != null ||
        _activeTransferSessionId != null;
    if (hasLingeringArtifacts) {
      _resetConnectionArtifacts(
        reason: reason == null
            ? 'release_transfer_admission'
            : 'release_transfer_admission_$reason',
        preserveTransferSlot: false,
        targetTransferSessionId: previousTransferId,
      );
    } else {
      _admissionRegistry.removeByContext(previousAdmission.context);
      _activeTransferSessionId = null;
      _remoteDeviceId = null;
      _remoteUserId = null;
      _remoteDisplayName = null;
      _incomingTransferId = null;
      _bufferedIncomingRequest = null;
      _queuedCandidates.clear();
      _preSessionCandidates.clear();
      _pendingOfferTransferIds.clear();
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
    return false;
  }
}

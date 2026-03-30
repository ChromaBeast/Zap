part of '../webrtc_manager.dart';

extension WebRTCConnectionCleanup on WebRTCManager {
  bool canReuseTransferSession({
    required String transferSessionId,
    required String targetDeviceId,
    String? targetUserId,
  }) {
    final session = _sessionStore.sessionFor(transferSessionId);
    final peerConnection = session?.peerConnection;
    final dataChannel = session?.dataChannel;
    if (peerConnection == null || dataChannel == null) {
      return false;
    }
    final peerState = peerConnection.connectionState;
    if (peerState == RTCPeerConnectionState.RTCPeerConnectionStateClosed ||
        peerState == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
        dataChannel.state != RTCDataChannelState.RTCDataChannelOpen) {
      return false;
    }
    final sameTarget = session?.remoteDeviceId == targetDeviceId &&
        (targetUserId == null || session?.remoteUserId == targetUserId);
    if (!sameTarget) {
      return false;
    }
    _resolveSessionForTransfer(transferSessionId, activate: true);
    return true;
  }

  Future<void> closeTransferSession({
    required String transferSessionId,
    required String reason,
    bool keepWarm = false,
    bool preserveTransferSlot = false,
  }) async {
    if (keepWarm) {
      _logTransferState('connection_kept_warm',
          transferId: transferSessionId,
          data: {
            'reason': reason,
          });
      return;
    }
    _resetConnectionArtifacts(
      reason: reason,
      preserveTransferSlot: preserveTransferSlot,
      targetTransferSessionId: transferSessionId,
    );
    _sessionStore.removeSession(transferSessionId);
  }

  void _resetConnectionArtifacts({
    required String reason,
    bool preserveTransferSlot = true,
    bool preserveSignalingContext = false,
    String? targetTransferSessionId,
  }) {
    final sessionId = targetTransferSessionId ?? _activeTransferSessionId;
    final targetSession =
        sessionId == null ? _session : _sessionStore.sessionFor(sessionId);
    if (sessionId != null && targetSession == null) {
      Get.log(
          'WebRTC: cleanup requested for missing transfer session $sessionId');
      _logTransferState('connection_artifacts_reset_missing_session', data: {
        'reason': reason,
        'targetTransferSessionId': targetTransferSessionId,
      });
    }

    final wasActiveSession = identical(targetSession, _session) ||
        sessionId == _activeTransferSessionId;
    final previousSessionId = sessionId;
    final previousAdmission = activeTransferAdmission;
    final previousRemoteDeviceId = targetSession?.remoteDeviceId;
    final previousRemoteUserId = targetSession?.remoteUserId;
    final previousPeerState =
        targetSession?.peerConnection?.connectionState?.toString();
    final previousIceState =
        targetSession?.peerConnection?.iceConnectionState?.toString();
    final previousDataState = targetSession?.dataChannel?.state?.toString();
    final previousDataChannel = targetSession?.dataChannel;
    final previousPeerConnection = targetSession?.peerConnection;

    if (previousDataChannel != null &&
        previousDataChannel.state != RTCDataChannelState.RTCDataChannelClosed) {
      unawaited(previousDataChannel.close());
    }
    previousPeerConnection?.close();
    if (targetSession != null) {
      targetSession.peerConnection = null;
      targetSession.dataChannel = null;
      if (!preserveSignalingContext) {
        targetSession.activeTransferSessionId = null;
        targetSession.remoteDeviceId = null;
        targetSession.remoteUserId = null;
        targetSession.remoteDisplayName = null;
        targetSession.lastReceivedOfferSdp = null;
      }
      targetSession.incomingTransferId = null;
      targetSession.bufferedIncomingRequest = null;
      targetSession.queuedCandidates.clear();
      targetSession.preSessionCandidates.clear();
      targetSession.pendingOfferTransferIds.clear();
      targetSession.lastSelectedIcePairLogKey = null;
      targetSession.allowPrivateHostCandidates = true;
    }

    if (wasActiveSession) {
      _peerConnection = null;
      _dataChannel = null;
      if (!preserveSignalingContext) {
        _activeTransferSessionId = null;
        _remoteDeviceId = null;
        _remoteUserId = null;
        _remoteDisplayName = null;
        _session.lastReceivedOfferSdp = null;
      }
      _incomingTransferId = null;
      _bufferedIncomingRequest = null;
      _queuedCandidates.clear();
      _preSessionCandidates.clear();
      _pendingOfferTransferIds.clear();
      _lastSelectedIcePairLogKey = null;
      _allowPrivateHostCandidates = true;
      turnDiagnostics.value = '';
      activeConnectionRoute.value = WebRTCConnectionRoute.unknown;
    }

    if (!preserveTransferSlot) {
      if (targetTransferSessionId != null) {
        final hadAdmission = _admissionRegistry.admissions.any(
            (admission) => admission.transferId == targetTransferSessionId);
        _admissionRegistry.removeByTransferId(targetTransferSessionId);
        if (!hadAdmission) {
          Get.log(
              'WebRTC: cleanup could not find transfer slot for $targetTransferSessionId');
          _logTransferState('connection_cleanup_missing_transfer_slot', data: {
            'targetTransferSessionId': targetTransferSessionId,
            'reason': reason,
          });
        }
      } else {
        _admissionRegistry.clear();
      }
    }

    _logTransferState('connection_artifacts_reset', data: {
      'reason': reason,
      'preserveTransferSlot': preserveTransferSlot,
      'preserveSignalingContext': preserveSignalingContext,
      'targetTransferSessionId': targetTransferSessionId,
      'previousSessionId': previousSessionId,
      'previousTransferSlot': previousAdmission?.context,
      'previousTransferKind': previousAdmission?.kind.name,
      'previousTransferId': previousAdmission?.transferId,
      'previousRemoteDeviceId': previousRemoteDeviceId,
      'previousRemoteUserId': previousRemoteUserId,
      'previousPeerState': previousPeerState,
      'previousIceState': previousIceState,
      'previousDataState': previousDataState,
    });
  }
}

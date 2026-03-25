part of '../webrtc_manager.dart';

extension WebRTCConnectionCleanup on WebRTCManager {
  void _resetConnectionArtifacts({
    required String reason,
    bool preserveTransferSlot = true,
    bool preserveSignalingContext = false,
    String? targetTransferSessionId,
  }) {
    final sessionId = targetTransferSessionId ?? _activeTransferSessionId;
    final targetSession =
        sessionId == null ? _session : _sessionStore.sessionFor(sessionId);
    if (sessionId != null && targetSession == null) return;

    final wasActiveSession =
        identical(targetSession, _session) || sessionId == _activeTransferSessionId;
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
        previousDataChannel.state !=
            RTCDataChannelState.RTCDataChannelClosed) {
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
        _admissionRegistry.removeByTransferId(targetTransferSessionId);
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

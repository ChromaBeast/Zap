part of '../webrtc_manager.dart';

extension WebRTCConnectionCleanup on WebRTCManager {
  void _resetConnectionArtifacts({
    required String reason,
    bool preserveTransferSlot = true,
    bool preserveSignalingContext = false,
  }) {
    final previousSessionId = _activeTransferSessionId;
    final previousSlot = _activeTransferSlot;
    final previousRemoteDeviceId = _remoteDeviceId;
    final previousRemoteUserId = _remoteUserId;
    final previousPeerState = _peerConnection?.connectionState?.toString();
    final previousIceState = _peerConnection?.iceConnectionState?.toString();
    final previousDataState = _dataChannel?.state?.toString();
    final previousDataChannel = _dataChannel;
    final previousPeerConnection = _peerConnection;

    if (previousDataChannel != null &&
        previousDataChannel.state !=
            RTCDataChannelState.RTCDataChannelClosed) {
      unawaited(previousDataChannel.close());
    }
    previousPeerConnection?.close();
    _peerConnection = null;
    _dataChannel = null;
    if (!preserveSignalingContext) {
      _activeTransferSessionId = null;
      _remoteDeviceId = null;
      _remoteUserId = null;
      _remoteDisplayName = null;
      _lastReceivedOfferSdp = null;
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

    if (!preserveTransferSlot) {
      _activeTransferSlot = null;
    }

    _logTransferState('connection_artifacts_reset', data: {
      'reason': reason,
      'preserveTransferSlot': preserveTransferSlot,
      'preserveSignalingContext': preserveSignalingContext,
      'previousSessionId': previousSessionId,
      'previousTransferSlot': previousSlot,
      'previousRemoteDeviceId': previousRemoteDeviceId,
      'previousRemoteUserId': previousRemoteUserId,
      'previousPeerState': previousPeerState,
      'previousIceState': previousIceState,
      'previousDataState': previousDataState,
    });
  }
}

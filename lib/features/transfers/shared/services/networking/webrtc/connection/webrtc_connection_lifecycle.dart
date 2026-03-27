part of '../webrtc_manager.dart';

extension WebRTCConnectionLifecycle on WebRTCManager {
  String? _sessionIdForPeerConnection(RTCPeerConnection peerConnection) {
    for (final sessionKey in _sessionStore.sessionKeys) {
      final session = _sessionStore.sessionFor(sessionKey);
      if (session != null &&
          identical(session.peerConnection, peerConnection)) {
        return sessionKey;
      }
    }

    if (identical(_session.peerConnection, peerConnection)) {
      return _session.activeTransferSessionId;
    }
    return null;
  }

  void _bindPeerConnectionHandlers() {
    final peerConnection = _peerConnection;
    if (peerConnection == null) return;

    peerConnection.onConnectionState =
        (state) => _handlePeerConnectionStateChanged(peerConnection, state);
    peerConnection.onIceConnectionState =
        (state) => _handleIceConnectionStateChanged(peerConnection, state);
    peerConnection.onIceGatheringState =
        (state) => _handleIceGatheringStateChanged(peerConnection, state);
    peerConnection.onDataChannel =
        (channel) => _handleIncomingDataChannel(peerConnection, channel);
    peerConnection.onIceCandidate =
        (candidate) => _handleLocalIceCandidate(peerConnection, candidate);
  }

  bool _isStalePeerConnection(RTCPeerConnection peerConnection) =>
      !identical(_peerConnection, peerConnection);

  void _handlePeerConnectionStateChanged(
    RTCPeerConnection peerConnection,
    RTCPeerConnectionState state,
  ) {
    if (_isStalePeerConnection(peerConnection)) {
      Get.log('WebRTC: Ignoring stale peer connection state change: $state');
      return;
    }

    Get.log('WebRTC: Connection state changed: $state');
    connectionState.value = state.toString();
    _logTransferState('connection_state_changed', data: {
      'state': state.toString(),
    });

    if (state == RTCPeerConnectionState.RTCPeerConnectionStateConnecting ||
        state == RTCPeerConnectionState.RTCPeerConnectionStateConnected ||
        state == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
        state == RTCPeerConnectionState.RTCPeerConnectionStateClosed) {
      unawaited(_logSelectedCandidatePair(
          trigger: 'connection_state_${state.toString()}'));
    }

    if (state == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
        state == RTCPeerConnectionState.RTCPeerConnectionStateClosed) {
      final sessionId = _sessionIdForPeerConnection(peerConnection);
      _resetConnectionArtifacts(
        reason: 'peer_connection_${state.toString()}',
        preserveTransferSlot: true,
        targetTransferSessionId: sessionId,
      );
    }
  }

  void _handleIceConnectionStateChanged(
    RTCPeerConnection peerConnection,
    RTCIceConnectionState state,
  ) {
    if (_isStalePeerConnection(peerConnection)) {
      Get.log('WebRTC: Ignoring stale ICE connection state change: $state');
      return;
    }

    Get.log('WebRTC: ICE Connection state changed: $state');
    iceConnectionState.value = state.toString();
    _logTransferState('ice_connection_state_changed', data: {
      'state': state.toString(),
    });

    if (state == RTCIceConnectionState.RTCIceConnectionStateChecking ||
        state == RTCIceConnectionState.RTCIceConnectionStateConnected ||
        state == RTCIceConnectionState.RTCIceConnectionStateCompleted ||
        state == RTCIceConnectionState.RTCIceConnectionStateFailed ||
        state == RTCIceConnectionState.RTCIceConnectionStateClosed) {
      unawaited(
          _logSelectedCandidatePair(trigger: 'ice_state_${state.toString()}'));
    }

    if (state == RTCIceConnectionState.RTCIceConnectionStateFailed ||
        state == RTCIceConnectionState.RTCIceConnectionStateClosed) {
      final sessionId = _sessionIdForPeerConnection(peerConnection);
      _resetConnectionArtifacts(
        reason: 'ice_connection_${state.toString()}',
        preserveTransferSlot: true,
        targetTransferSessionId: sessionId,
      );
    }
  }

  void _handleIceGatheringStateChanged(
    RTCPeerConnection peerConnection,
    RTCIceGatheringState state,
  ) {
    if (_isStalePeerConnection(peerConnection)) {
      Get.log('WebRTC: Ignoring stale ICE gathering state change: $state');
      return;
    }

    Get.log('WebRTC: ICE Gathering state changed: $state');
    iceGatheringState.value = state.toString();
    _logTransferState('ice_gathering_state_changed', data: {
      'state': state.toString(),
    });
  }

  void _handleIncomingDataChannel(
    RTCPeerConnection peerConnection,
    RTCDataChannel channel,
  ) {
    if (_isStalePeerConnection(peerConnection)) {
      Get.log('WebRTC: Ignoring data channel from stale peer connection');
      unawaited(channel.close());
      return;
    }

    _logTransferState('data_channel_received', data: {
      'label': channel.label,
    });
    _setupDataChannel(
      channel,
      transferSessionId: _sessionIdForPeerConnection(peerConnection),
    );
  }

  void _handleLocalIceCandidate(
    RTCPeerConnection peerConnection,
    RTCIceCandidate candidate,
  ) {
    if (_isStalePeerConnection(peerConnection)) {
      Get.log(
          'WebRTC: Ignoring local ICE candidate from stale peer connection');
      return;
    }

    _logTransferState('local_candidate_generated', data: {
      'candidateType': _candidateType(candidate),
      'candidateProtocol': _candidateProtocol(candidate),
      'candidateAddress': _candidateAddress(candidate),
      'candidateRelatedAddress': _candidateRelatedAddress(candidate),
    });
    final sessionId = _sessionIdForPeerConnection(peerConnection);
    if (sessionId != null) {
      _resolveSessionForTransfer(sessionId, activate: true);
    }
    if (_myDeviceId != null &&
        _remoteDeviceId != null &&
        _remoteUserId != null &&
        sessionId != null) {
      _signaling?.sendCandidate(
        _remoteUserId!,
        _remoteDeviceId!,
        _myDeviceId!,
        sessionId,
        WebRTCIceCandidateSignal(
          senderId: _signaling?.userId ?? '',
          senderDeviceId: _myDeviceId!,
          transferId: sessionId,
          timestamp: DateTime.now().millisecondsSinceEpoch,
          candidate: candidate.candidate ?? '',
          sdpMid: candidate.sdpMid,
          sdpMLineIndex: candidate.sdpMLineIndex,
        ),
      );
    }
  }
}

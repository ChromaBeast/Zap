part of '../webrtc_manager.dart';

extension WebRTCConnectionLifecycle on WebRTCManager {
  void _bindPeerConnectionHandlers() {
    if (_peerConnection == null) return;

    _peerConnection!.onConnectionState = _handlePeerConnectionStateChanged;
    _peerConnection!.onIceConnectionState = _handleIceConnectionStateChanged;
    _peerConnection!.onIceGatheringState = _handleIceGatheringStateChanged;
    _peerConnection!.onDataChannel = _handleIncomingDataChannel;
    _peerConnection!.onIceCandidate = _handleLocalIceCandidate;
  }

  void _handlePeerConnectionStateChanged(RTCPeerConnectionState state) {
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
      _resetConnectionArtifacts(
        reason: 'peer_connection_${state.toString()}',
        preserveTransferSlot: true,
      );
    }
  }

  void _handleIceConnectionStateChanged(RTCIceConnectionState state) {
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
      _resetConnectionArtifacts(
        reason: 'ice_connection_${state.toString()}',
        preserveTransferSlot: true,
      );
    }
  }

  void _handleIceGatheringStateChanged(RTCIceGatheringState state) {
    Get.log('WebRTC: ICE Gathering state changed: $state');
    iceGatheringState.value = state.toString();
    _logTransferState('ice_gathering_state_changed', data: {
      'state': state.toString(),
    });
  }

  void _handleIncomingDataChannel(RTCDataChannel channel) {
    _logTransferState('data_channel_received', data: {
      'label': channel.label,
    });
    _setupDataChannel(channel);
  }

  void _handleLocalIceCandidate(RTCIceCandidate candidate) {
    _logTransferState('local_candidate_generated', data: {
      'candidateType': _candidateType(candidate),
    });
    if (_myDeviceId != null &&
        _remoteDeviceId != null &&
        _remoteUserId != null &&
        _activeTransferSessionId != null) {
      _signaling?.sendCandidate(
        _remoteUserId!,
        _remoteDeviceId!,
        _myDeviceId!,
        _activeTransferSessionId!,
        {
          'candidate': candidate.candidate,
          'sdpMid': candidate.sdpMid,
          'sdpMLineIndex': candidate.sdpMLineIndex,
        },
      );
    }
  }
}

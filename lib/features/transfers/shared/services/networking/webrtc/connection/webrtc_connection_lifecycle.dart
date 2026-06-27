part of '../webrtc_manager.dart';

extension WebRTCConnectionLifecycle on WebRTCManager {
  String? _sessionIdForPeerConnection(RTCPeerConnection peerConnection) {
    return _sessionStore.findSessionKey(
      (session) => identical(session.peerConnection, peerConnection),
    );
  }

  void _bindPeerConnectionHandlers({String? transferSessionId}) {
    final session = transferSessionId == null
        ? _session
        : _sessionStore.sessionFor(transferSessionId);
    final peerConnection = session?.peerConnection;
    if (peerConnection == null) return;
    final sessionId =
        transferSessionId ?? _sessionIdForPeerConnection(peerConnection);
    if (sessionId == null) return;

    peerConnection.onConnectionState = (state) =>
        _handlePeerConnectionStateChanged(peerConnection, state,
            transferSessionId: sessionId);
    peerConnection.onIceConnectionState = (state) =>
        _handleIceConnectionStateChanged(peerConnection, state,
            transferSessionId: sessionId);
    peerConnection.onIceGatheringState = (state) =>
        _handleIceGatheringStateChanged(peerConnection, state,
            transferSessionId: sessionId);
    peerConnection.onDataChannel =
        (channel) => _handleIncomingDataChannel(peerConnection, channel);
    peerConnection.onIceCandidate =
        (candidate) => _handleLocalIceCandidate(peerConnection, candidate);
  }

  bool _isTrackedPeerConnection(
    RTCPeerConnection peerConnection, {
    String? transferSessionId,
  }) {
    final sessionId =
        transferSessionId ?? _sessionIdForPeerConnection(peerConnection);
    if (sessionId == null) return false;
    final session = _sessionStore.sessionFor(sessionId);
    return session != null && identical(session.peerConnection, peerConnection);
  }

  void _handlePeerConnectionStateChanged(
    RTCPeerConnection peerConnection,
    RTCPeerConnectionState state, {
    String? transferSessionId,
  }) {
    final sessionId =
        transferSessionId ?? _sessionIdForPeerConnection(peerConnection);
    if (!_isTrackedPeerConnection(
      peerConnection,
      transferSessionId: sessionId,
    )) {
      Zap.log('WebRTC: Ignoring stale peer connection state change: $state');
      return;
    }

    Zap.log('WebRTC: Connection state changed: $state');
    if (sessionId != null) {
      _updateSessionConnectionSnapshot(
        sessionId,
        connectionStateValue: state.toString(),
      );
    }
    _logTransferState('connection_state_changed', transferId: sessionId, data: {
      'state': state.toString(),
    });

    if (state == RTCPeerConnectionState.RTCPeerConnectionStateConnecting ||
        state == RTCPeerConnectionState.RTCPeerConnectionStateConnected ||
        state == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
        state == RTCPeerConnectionState.RTCPeerConnectionStateClosed) {
      unawaited(_logSelectedCandidatePair(
        trigger: 'connection_state_${state.toString()}',
        transferSessionId: sessionId,
      ));
    }

    if (state == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
        state == RTCPeerConnectionState.RTCPeerConnectionStateClosed) {
      _resetConnectionArtifacts(
        reason: 'peer_connection_${state.toString()}',
        preserveTransferSlot: true,
        targetTransferSessionId: sessionId,
      );
    }
  }

  void _handleIceConnectionStateChanged(
    RTCPeerConnection peerConnection,
    RTCIceConnectionState state, {
    String? transferSessionId,
  }) {
    final sessionId =
        transferSessionId ?? _sessionIdForPeerConnection(peerConnection);
    if (!_isTrackedPeerConnection(
      peerConnection,
      transferSessionId: sessionId,
    )) {
      Zap.log('WebRTC: Ignoring stale ICE connection state change: $state');
      return;
    }

    Zap.log('WebRTC: ICE Connection state changed: $state');
    if (sessionId != null) {
      _updateSessionConnectionSnapshot(
        sessionId,
        iceConnectionStateValue: state.toString(),
      );
    }
    _logTransferState('ice_connection_state_changed',
        transferId: sessionId,
        data: {
          'state': state.toString(),
        });

    if (state == RTCIceConnectionState.RTCIceConnectionStateChecking ||
        state == RTCIceConnectionState.RTCIceConnectionStateConnected ||
        state == RTCIceConnectionState.RTCIceConnectionStateCompleted ||
        state == RTCIceConnectionState.RTCIceConnectionStateFailed ||
        state == RTCIceConnectionState.RTCIceConnectionStateClosed) {
      unawaited(_logSelectedCandidatePair(
        trigger: 'ice_state_${state.toString()}',
        transferSessionId: sessionId,
      ));
    }

    if (state == RTCIceConnectionState.RTCIceConnectionStateFailed ||
        state == RTCIceConnectionState.RTCIceConnectionStateClosed) {
      _resetConnectionArtifacts(
        reason: 'ice_connection_${state.toString()}',
        preserveTransferSlot: true,
        targetTransferSessionId: sessionId,
      );
    }
  }

  void _handleIceGatheringStateChanged(
    RTCPeerConnection peerConnection,
    RTCIceGatheringState state, {
    String? transferSessionId,
  }) {
    final sessionId =
        transferSessionId ?? _sessionIdForPeerConnection(peerConnection);
    if (!_isTrackedPeerConnection(
      peerConnection,
      transferSessionId: sessionId,
    )) {
      Zap.log('WebRTC: Ignoring stale ICE gathering state change: $state');
      return;
    }

    Zap.log('WebRTC: ICE Gathering state changed: $state');
    if (sessionId != null) {
      _updateSessionConnectionSnapshot(
        sessionId,
        iceGatheringStateValue: state.toString(),
      );
    }
    _logTransferState('ice_gathering_state_changed',
        transferId: sessionId,
        data: {
          'state': state.toString(),
        });
  }

  void _handleIncomingDataChannel(
    RTCPeerConnection peerConnection,
    RTCDataChannel channel,
  ) {
    final sessionId = _sessionIdForPeerConnection(peerConnection);
    if (!_isTrackedPeerConnection(
      peerConnection,
      transferSessionId: sessionId,
    )) {
      Zap.log('WebRTC: Ignoring data channel from stale peer connection');
      unawaited(channel.close());
      return;
    }

    _logTransferState('data_channel_received', transferId: sessionId, data: {
      'label': channel.label,
    });
    _setupDataChannel(
      channel,
      transferSessionId: sessionId,
    );
  }

  void _handleLocalIceCandidate(
    RTCPeerConnection peerConnection,
    RTCIceCandidate candidate,
  ) {
    final sessionId = _sessionIdForPeerConnection(peerConnection);
    if (!_isTrackedPeerConnection(
      peerConnection,
      transferSessionId: sessionId,
    )) {
      Zap.log(
          'WebRTC: Ignoring local ICE candidate from stale peer connection');
      return;
    }

    _logTransferState('local_candidate_generated',
        transferId: sessionId,
        data: {
          'candidateType': _candidateType(candidate),
          'candidateProtocol': _candidateProtocol(candidate),
          'candidateAddress': _candidateAddress(candidate),
          'candidateRelatedAddress': _candidateRelatedAddress(candidate),
        });
    final session =
        sessionId == null ? null : _sessionStore.sessionFor(sessionId);
    if (_myDeviceId != null &&
        session?.remoteDeviceId != null &&
        session?.remoteUserId != null &&
        sessionId != null) {
      _signaling?.sendCandidate(
        session!.remoteUserId!,
        session.remoteDeviceId!,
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
        allowBatching: session.remoteSupportsCandidateBatching,
      );
    }
  }
}

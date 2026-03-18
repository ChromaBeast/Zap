part of 'webrtc_manager.dart';

extension WebRTCConnectionHandlerConnect on WebRTCManager {
  /// Starts a WebRTC connection to a target device.
  Future<void> startConnection(String targetDeviceId,
      {String? targetUserId,
      String? displayName,
      String? transferSessionId,
      bool forceRelay = false}) async {
    if (transferSessionId == null || transferSessionId.isEmpty) {
      throw Exception('Transfer session is required for signaling');
    }
    _activeTransferSessionId = transferSessionId;
    _logTransferState('connect_requested', transferId: transferSessionId, data: {
      'targetDeviceId': targetDeviceId,
      'targetUserId': targetUserId,
      'displayName': displayName,
      'forceRelay': forceRelay,
    });
    if (_remoteDeviceId == targetDeviceId &&
        _peerConnection != null &&
        _dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      Get.log('WebRTC: Reusing existing open connection to $targetDeviceId');
      _remoteDisplayName = displayName ?? _remoteDisplayName;
      _logTransferState('connect_reused_existing_channel',
          transferId: transferSessionId);
      return;
    }

    _remoteDeviceId = targetDeviceId;
    _remoteDisplayName = displayName;
    final auth = _auth ?? Get.find<AuthService>();
    _remoteUserId = targetUserId ?? auth.currentUser?.uid;
    _isInitiator = true;

    _peerConnection = null;
    final config = Map<String, dynamic>.from(_config);
    if (forceRelay) {
      config['iceTransportPolicy'] = 'relay';
      Get.log('WebRTC: Forcing TURN relay for connection attempt');
    }
    _peerConnection = await createPeerConnection(config);
    _logTransferState('peer_connection_created', transferId: transferSessionId, data: {
      'iceTransportPolicy': config['iceTransportPolicy'],
    });

    _peerConnection!.onConnectionState = (state) {
      Get.log('WebRTC: Connection state changed: $state');
      connectionState.value = state.toString();
      _logTransferState('connection_state_changed', data: {
        'state': state.toString(),
      });
    };
    _peerConnection!.onIceConnectionState = (state) {
      Get.log('WebRTC: ICE Connection state changed: $state');
      iceConnectionState.value = state.toString();
      _logTransferState('ice_connection_state_changed', data: {
        'state': state.toString(),
      });
    };
    _peerConnection!.onIceGatheringState = (state) {
      Get.log('WebRTC: ICE Gathering state changed: $state');
      iceGatheringState.value = state.toString();
      _logTransferState('ice_gathering_state_changed', data: {
        'state': state.toString(),
      });
    };

    _dataChannel = await _peerConnection!.createDataChannel(
      'fileTransfer',
      RTCDataChannelInit(),
    );
    _logTransferState('data_channel_created', transferId: transferSessionId, data: {
      'label': _dataChannel?.label,
      'forceRelay': forceRelay,
    });
    _setupDataChannel(_dataChannel!);

    _peerConnection!.onIceCandidate = (candidate) {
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
    };

    final offer = await _peerConnection!.createOffer();
    await _peerConnection!.setLocalDescription(offer);
    _logTransferState('offer_created', transferId: transferSessionId, data: {
      'sdpType': offer.type,
      'forceRelay': forceRelay,
    });

    if (_myDeviceId != null &&
        _remoteDeviceId != null &&
        _remoteUserId != null &&
        _activeTransferSessionId != null) {
      await _signaling?.sendOffer(
        _remoteUserId!,
        _remoteDeviceId!,
        _myDeviceId!,
        _activeTransferSessionId!,
        {
          'sdp': offer.sdp,
          'sdpType': offer.type,
        },
      );
      _logTransferState('offer_sent', transferId: transferSessionId);
    }
  }

  /// Handles network changes and attempts ICE restart if connection is lost.
  Future<void> handleNetworkChange() async {
    if (_peerConnection != null) {
      final connectionState = _peerConnection!.iceConnectionState;
      if (connectionState ==
              RTCIceConnectionState.RTCIceConnectionStateDisconnected ||
          connectionState ==
              RTCIceConnectionState.RTCIceConnectionStateFailed) {
        Get.log('WebRTC: Network may be restored, attempting ICE restart');
        _logTransferState('ice_restart_requested');
        await _restartIce();
      }
    }
  }

  /// Restarts the ICE gathering process.
  Future<void> _restartIce() async {
    if (_peerConnection == null) return;

    try {
      final offer = await _peerConnection!.createOffer({
        'iceRestart': true,
      });
      await _peerConnection!.setLocalDescription(offer);
      _logTransferState('ice_restart_offer_created', data: {
        'sdpType': offer.type,
      });

      if (_myDeviceId != null &&
          _remoteDeviceId != null &&
          _remoteUserId != null &&
          _activeTransferSessionId != null) {
        await _signaling?.sendOffer(
          _remoteUserId!,
          _remoteDeviceId!,
          _myDeviceId!,
          _activeTransferSessionId!,
          {
            'sdp': offer.sdp,
            'sdpType': offer.type,
          },
        );
        _logTransferState('ice_restart_offer_sent');
      }
    } catch (e) {
      Get.log('WebRTC: Error restarting ICE: $e');
      _logTransferState('ice_restart_failed', data: {
        'error': e.toString(),
      });
    }
  }

  /// Waits until the data channel is in an open state.
  Future<void> waitUntilConnected({int timeoutSeconds = 30}) async {
    if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      _logTransferState('wait_open_skipped_already_open');
      return;
    }

    final completer = Completer<void>();
    Timer? pollTimer;
    Timer? timeoutTimer;
    _logTransferState('wait_open_started', data: {
      'timeoutSeconds': timeoutSeconds,
    });

    pollTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
        pollTimer?.cancel();
        timeoutTimer?.cancel();
        _logTransferState('wait_open_completed');
        if (!completer.isCompleted) completer.complete();
      }
    });

    timeoutTimer = Timer(Duration(seconds: timeoutSeconds), () {
      pollTimer?.cancel();
      _logTransferState('wait_open_timed_out', data: {
        'timeoutSeconds': timeoutSeconds,
      });
      if (!completer.isCompleted) {
        completer.completeError(TimeoutException(
            'WebRTC connection timed out after ${timeoutSeconds}s'));
      }
    });

    return completer.future;
  }
}

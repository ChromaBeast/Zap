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
    if (_remoteDeviceId == targetDeviceId &&
        _peerConnection != null &&
        _dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      Get.log('WebRTC: Reusing existing open connection to $targetDeviceId');
      _remoteDisplayName = displayName ?? _remoteDisplayName;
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

    _peerConnection!.onConnectionState = (state) {
      Get.log('WebRTC: Connection state changed: $state');
      connectionState.value = state.toString();
    };
    _peerConnection!.onIceConnectionState = (state) {
      Get.log('WebRTC: ICE Connection state changed: $state');
      iceConnectionState.value = state.toString();
    };
    _peerConnection!.onIceGatheringState = (state) {
      Get.log('WebRTC: ICE Gathering state changed: $state');
      iceGatheringState.value = state.toString();
    };

    _dataChannel = await _peerConnection!.createDataChannel(
      'fileTransfer',
      RTCDataChannelInit(),
    );
    _setupDataChannel(_dataChannel!);

    _peerConnection!.onIceCandidate = (candidate) {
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
      }
    } catch (e) {
      Get.log('WebRTC: Error restarting ICE: $e');
    }
  }

  /// Waits until the data channel is in an open state.
  Future<void> waitUntilConnected({int timeoutSeconds = 30}) async {
    if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) return;

    final completer = Completer<void>();
    Timer? pollTimer;
    Timer? timeoutTimer;

    pollTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
        pollTimer?.cancel();
        timeoutTimer?.cancel();
        if (!completer.isCompleted) completer.complete();
      }
    });

    timeoutTimer = Timer(Duration(seconds: timeoutSeconds), () {
      pollTimer?.cancel();
      if (!completer.isCompleted) {
        completer.completeError(TimeoutException(
            'WebRTC connection timed out after ${timeoutSeconds}s'));
      }
    });

    return completer.future;
  }
}

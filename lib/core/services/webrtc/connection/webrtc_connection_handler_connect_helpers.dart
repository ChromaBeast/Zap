part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerConnectHelpers on WebRTCManager {
  void _prepareConnectionAttemptState({
    required String targetDeviceId,
    required String? targetUserId,
    required String? displayName,
    required String transferSessionId,
    required bool allowPrivateHostCandidates,
    required bool forceRelay,
    required String turnServerGroup,
    required List<String> turnUrls,
  }) {
    connectionState.value = '';
    iceConnectionState.value = '';
    iceGatheringState.value = '';
    dataChannelState.value = '';
    activeConnectionRoute.value = WebRTCConnectionRoute.unknown;
    _resolveSessionForTransfer(transferSessionId, activate: true);

    _resetConnectionArtifacts(
      reason: 'start_connection_${forceRelay ? 'relay' : 'direct'}',
      preserveTransferSlot: true,
      targetTransferSessionId: transferSessionId,
    );
    _activeTransferSessionId = transferSessionId;
    _remoteDeviceId = targetDeviceId;
    _remoteDisplayName = displayName;
    _allowPrivateHostCandidates = allowPrivateHostCandidates;
    final auth = _auth ?? Get.find<AuthService>();
    _remoteUserId = targetUserId ?? auth.currentUser?.uid;
    _isInitiator = true;
    turnDiagnostics.value = [
      'session=$transferSessionId',
      'policy=${forceRelay ? 'relay' : 'all'}',
      'turnGroup=$turnServerGroup',
      'turnUrlCount=${turnUrls.length}',
      if (turnUrls.isNotEmpty) 'servers=${turnUrls.join(',')}',
    ].join(' | ');
  }

  Future<void> _createConnectionArtifacts({
    required String transferSessionId,
    required bool forceRelay,
    required String turnServerGroup,
    required List<String> turnUrls,
  }) async {
    final config = Map<String, dynamic>.from(_config);
    if (forceRelay) {
      config['iceTransportPolicy'] = 'relay';
      Get.log('WebRTC: Forcing TURN relay for connection attempt');
    }
    _peerConnection = await createPeerConnection(config);
    _logTransferState('peer_connection_created',
        transferId: transferSessionId,
        data: {
          'iceTransportPolicy': config['iceTransportPolicy'],
          'turnServerGroup': turnServerGroup,
          'turnUrls': turnUrls,
        });
    _bindPeerConnectionHandlers();

    _dataChannel = await _peerConnection!.createDataChannel(
      'fileTransfer',
      RTCDataChannelInit(),
    );
    _logTransferState('data_channel_created',
        transferId: transferSessionId,
        data: {
          'label': _dataChannel?.label,
          'forceRelay': forceRelay,
        });
    _setupDataChannel(
      _dataChannel!,
      transferSessionId: transferSessionId,
    );
  }

  Future<void> _sendOfferForCurrentConnection({
    required String transferSessionId,
    required bool forceRelay,
  }) async {
    final offer = await _peerConnection!.createOffer();
    await _peerConnection!.setLocalDescription(offer);
    _logTransferState('offer_created', transferId: transferSessionId, data: {
      'sdpType': offer.type,
      'forceRelay': forceRelay,
    });

    if (_myDeviceId == null ||
        _remoteDeviceId == null ||
        _remoteUserId == null ||
        _activeTransferSessionId == null) {
      return;
    }

    await _signaling?.sendOffer(
      _remoteUserId!,
      _remoteDeviceId!,
      _myDeviceId!,
      _activeTransferSessionId!,
      WebRTCOfferSignal(
        senderId: _signaling?.userId ?? '',
        senderDeviceId: _myDeviceId!,
        transferId: _activeTransferSessionId!,
        timestamp: DateTime.now().millisecondsSinceEpoch,
        sdp: offer.sdp ?? '',
        sdpType: offer.type ?? 'offer',
      ),
    );
    _logTransferState('offer_sent', transferId: transferSessionId);
  }

  Future<void> _sendIceRestartOffer() async {
    final offer = await _peerConnection!.createOffer({
      'iceRestart': true,
    });
    await _peerConnection!.setLocalDescription(offer);
    _logTransferState('ice_restart_offer_created', data: {
      'sdpType': offer.type,
    });

    if (_myDeviceId == null ||
        _remoteDeviceId == null ||
        _remoteUserId == null ||
        _activeTransferSessionId == null) {
      return;
    }

    await _signaling?.sendOffer(
      _remoteUserId!,
      _remoteDeviceId!,
      _myDeviceId!,
      _activeTransferSessionId!,
      WebRTCOfferSignal(
        senderId: _signaling?.userId ?? '',
        senderDeviceId: _myDeviceId!,
        transferId: _activeTransferSessionId!,
        timestamp: DateTime.now().millisecondsSinceEpoch,
        sdp: offer.sdp ?? '',
        sdpType: offer.type ?? 'offer',
      ),
    );
    _logTransferState('ice_restart_offer_sent');
  }
}

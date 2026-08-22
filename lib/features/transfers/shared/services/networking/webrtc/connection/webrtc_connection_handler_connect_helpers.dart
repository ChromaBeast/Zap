part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerConnectHelpers on WebRTCManager {
  void _prepareConnectionAttemptState({
    required String targetDeviceId,
    required String? targetUserId,
    required String? displayName,
    required String transferSessionId,
    required bool allowPrivateHostCandidates,
    required bool forceRelay,
    required WebRTCConnectionProfile connectionProfile,
    required String turnServerGroup,
    required List<String> turnUrls,
  }) {
    final session =
        _resolveSessionForTransfer(transferSessionId, activate: true);
    _throwIfTransferCancelled(transferSessionId);

    _resetConnectionArtifacts(
      reason: 'start_connection_${forceRelay ? 'relay' : 'direct'}',
      preserveTransferSlot: true,
      targetTransferSessionId: transferSessionId,
    );
    _activeTransferSessionId = transferSessionId;
    session.remoteDeviceId = targetDeviceId;
    session.remoteDisplayName = displayName;
    session.allowPrivateHostCandidates = allowPrivateHostCandidates;
    session.connectionProfile = connectionProfile;
    final auth = _auth ?? Zap.find<AuthService>();
    session.remoteUserId = targetUserId ?? auth.currentUser?.uid;
    session.isInitiator = true;
    _clearSessionConnectionSnapshot(session);
    final turnRegion = _resolveTurnRegion();
    final diagnostics = [
      'session=$transferSessionId',
      'profile=${connectionProfile.label}',
      'policy=${forceRelay ? 'relay' : 'all'}',
      'turnGroup=$turnServerGroup',
      'turnRegion=$turnRegion',
      'turnUrlCount=${turnUrls.length}',
      if (TransferDiagnosticsPolicy.verboseLogging && turnUrls.isNotEmpty)
        'servers=${turnUrls.join(',')}',
    ].join(' | ');
    _updateSessionConnectionSnapshot(
      transferSessionId,
      turnDiagnosticsValue: diagnostics,
      connectionRoute: WebRTCConnectionRoute.unknown,
    );
  }

  Future<void> _createConnectionArtifacts({
    required String transferSessionId,
    required bool forceRelay,
    required WebRTCConnectionProfile connectionProfile,
    required String turnServerGroup,
    required List<String> turnUrls,
    Map<String, dynamic>? configuration,
  }) async {
    final session =
        _resolveSessionForTransfer(transferSessionId, activate: true);
    _throwIfTransferCancelled(transferSessionId);
    // Callers that already built and reported a configuration hand it in: it is
    // re-read from GetStorage otherwise, and a TURN credential refresh landing
    // between the two builds would hand createPeerConnection a configuration
    // different from the one the connect telemetry describes.
    final config = configuration ??
        _buildRtcConfiguration(
          connectionProfile: connectionProfile,
          forceRelay: forceRelay,
        );
    if (forceRelay) {
      Zap.log('WebRTC: Forcing TURN relay for connection attempt');
    }
    session.peerConnection = await createPeerConnection(config);
    _logTransferState('peer_connection_created',
        transferId: transferSessionId,
        data: {
          'connectionProfile': connectionProfile.name,
          'iceTransportPolicy': config['iceTransportPolicy'],
          'iceCandidatePoolSize': config['iceCandidatePoolSize'],
          'turnServerGroup': turnServerGroup,
          'turnRegion': _resolveTurnRegion(),
          'turnUrls': turnUrls,
        });
    _bindPeerConnectionHandlers(transferSessionId: transferSessionId);

    final dcInit = RTCDataChannelInit()
      ..negotiated = true
      ..id = 0
      ..ordered = true;
    session.dataChannel = await session.peerConnection!.createDataChannel(
      'fileTransfer',
      dcInit,
    );
    _logTransferState('data_channel_created',
        transferId: transferSessionId,
        data: {
          'label': session.dataChannel?.label,
          'forceRelay': forceRelay,
          'connectionProfile': connectionProfile.name,
          'negotiated': true,
        });
    _setupDataChannel(
      session.dataChannel!,
      transferSessionId: transferSessionId,
    );
  }

  Future<void> _sendOfferForCurrentConnection({
    required String transferSessionId,
    required bool forceRelay,
  }) async {
    final session =
        _resolveSessionForTransfer(transferSessionId, activate: true);
    _throwIfTransferCancelled(transferSessionId);
    final peerConnection = session.peerConnection;
    if (peerConnection == null) {
      throw StateError(
        'Cannot send offer for $transferSessionId without a peer connection.',
      );
    }
    final offer = await peerConnection.createOffer();
    await peerConnection.setLocalDescription(offer);
    _logTransferState('offer_created', transferId: transferSessionId, data: {
      'sdpType': offer.type,
      'forceRelay': forceRelay,
    });

    if (_myDeviceId == null ||
        session.remoteDeviceId == null ||
        session.remoteUserId == null) {
      return;
    }

    await _signaling?.sendOffer(
      session.remoteUserId!,
      session.remoteDeviceId!,
      _myDeviceId!,
      transferSessionId,
      WebRTCOfferSignal(
        senderId: _signaling?.userId ?? '',
        senderDeviceId: _myDeviceId!,
        transferId: transferSessionId,
        timestamp: DateTime.now().millisecondsSinceEpoch,
        sdp: offer.sdp ?? '',
        sdpType: offer.type ?? 'offer',
        supportsCandidateBatching: webRtcSupportsCandidateBatching,
        supportsNegotiatedDc: webRtcSupportsNegotiatedDataChannel,
      ),
    );
    _logTransferState('offer_sent', transferId: transferSessionId);
  }

  Future<void> _sendIceRestartOffer({bool forceRelay = false}) async {
    final offer = await _peerConnection!.createOffer({
      'iceRestart': true,
    });
    await _peerConnection!.setLocalDescription(offer);
    _logTransferState('ice_restart_offer_created', data: {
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
        supportsCandidateBatching: webRtcSupportsCandidateBatching,
        supportsNegotiatedDc: webRtcSupportsNegotiatedDataChannel,
      ),
    );
    _logTransferState('ice_restart_offer_sent', data: {
      'forceRelay': forceRelay,
    });
  }
}

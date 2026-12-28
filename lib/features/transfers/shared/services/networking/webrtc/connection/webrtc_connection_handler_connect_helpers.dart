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
    session.usingRelayCandidates = forceRelay;
    session.relayEscalationAttempted = false;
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
    session.peerConnection = await _takeOrCreatePeerConnection(config);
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

    // Negotiated channels must exist on both peers before negotiation and
    // never fire onDataChannel. A peer that predates the capability flag
    // would neither create the id-0 channel nor learn about ours, hanging
    // the transfer, so fall back to the in-band channel until the remote
    // has advertised support (its answer carries the flag for later
    // reconnects within this session).
    final negotiateDataChannel = session.remoteSupportsNegotiatedDataChannel;
    final dcInit = RTCDataChannelInit()
      ..negotiated = negotiateDataChannel
      ..ordered = true;
    if (negotiateDataChannel) {
      dcInit.id = 0;
    }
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
          'negotiated': negotiateDataChannel,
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
        supportsNegotiatedDc: session.remoteSupportsNegotiatedDataChannel,
        transferFeatures:
            parseWebRtcTransferFeatures(webRtcLocalTransferFeatures),
      ),
    );
    _logTransferState('offer_sent', transferId: transferSessionId);
  }

  Future<void> _sendIceRestartOffer(
    WebRTCTransferSession session, {
    required String? transferSessionId,
    bool forceRelay = false,
  }) async {
    if (forceRelay) {
      // Escalation path: add TURN to the live peer connection in place so
      // the restart actually gathers relay candidates (no DTLS teardown).
      await _applyRelayConfiguration(session, transferSessionId);
    }
    // Refreshing the relay credentials takes time; the session may be gone.
    final peerConnection = session.peerConnection;
    if (peerConnection == null) return;
    final offer = await peerConnection.createOffer({
      'iceRestart': true,
    });
    await peerConnection.setLocalDescription(offer);
    _logTransferState('ice_restart_offer_created',
        transferId: transferSessionId,
        data: {
          'sdpType': offer.type,
          'forceRelay': forceRelay,
        });

    final remoteUserId = session.remoteUserId;
    final remoteDeviceId = session.remoteDeviceId;
    if (_myDeviceId == null ||
        remoteDeviceId == null ||
        remoteUserId == null ||
        transferSessionId == null) {
      return;
    }

    await _signaling?.sendOffer(
      remoteUserId,
      remoteDeviceId,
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
        transferFeatures:
            parseWebRtcTransferFeatures(webRtcLocalTransferFeatures),
      ),
    );
    _logTransferState('ice_restart_offer_sent',
        transferId: transferSessionId, data: {
      'forceRelay': forceRelay,
    });
  }
}

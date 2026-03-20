part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerConnect on WebRTCManager {
  /// Starts a WebRTC connection to a target device.
  Future<void> startConnection(String targetDeviceId,
      {String? targetUserId,
      String? displayName,
      String? transferSessionId,
      bool forceRelay = false,
      bool allowPrivateHostCandidates = true}) async {
    if (transferSessionId == null || transferSessionId.isEmpty) {
      throw Exception('Transfer session is required for signaling');
    }
    if (hasConflictingSession(transferSessionId)) {
      _logTransferState('connect_blocked_conflicting_session',
          transferId: transferSessionId,
          data: {
            'activeSessionId': _activeTransferSessionId,
            'targetDeviceId': targetDeviceId,
          });
      throw StateError('Another WebRTC transfer is already in progress.');
    }
    if (_remoteDeviceId == targetDeviceId &&
        _peerConnection != null &&
        _dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      Get.log('WebRTC: Reusing existing open connection to $targetDeviceId');
      _remoteDisplayName = displayName ?? _remoteDisplayName;
      _logTransferState('connect_reused_existing_channel',
          transferId: transferSessionId);
      return;
    }
    connectionState.value = '';
    iceConnectionState.value = '';
    iceGatheringState.value = '';
    dataChannelState.value = '';
    activeConnectionRoute.value = WebRTCConnectionRoute.unknown;

    _resetConnectionArtifacts(
      reason: 'start_connection_${forceRelay ? 'relay' : 'direct'}',
      preserveTransferSlot: true,
    );
    _activeTransferSessionId = transferSessionId;
    _remoteDeviceId = targetDeviceId;
    _remoteDisplayName = displayName;
    _allowPrivateHostCandidates = allowPrivateHostCandidates;
    final auth = _auth ?? Get.find<AuthService>();
    _remoteUserId = targetUserId ?? auth.currentUser?.uid;
    _isInitiator = true;
    final turnUrls = _extractTurnUrls(configOverride: _config);
    final turnServerGroup = _describeTurnServerGroup(turnUrls);
    turnDiagnostics.value = [
      'session=$transferSessionId',
      'policy=${forceRelay ? 'relay' : 'all'}',
      'turnGroup=$turnServerGroup',
      'turnUrlCount=${turnUrls.length}',
      if (turnUrls.isNotEmpty) 'servers=${turnUrls.join(',')}',
    ].join(' | ');
    _logTransferState('connect_requested',
        transferId: transferSessionId,
        data: {
          'targetDeviceId': targetDeviceId,
          'targetUserId': targetUserId,
          'displayName': displayName,
          'forceRelay': forceRelay,
          'allowPrivateHostCandidates': allowPrivateHostCandidates,
          'turnServerGroup': turnServerGroup,
          'turnUrlCount': turnUrls.length,
          'turnUrls': turnUrls,
        });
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
    _setupDataChannel(_dataChannel!);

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
    } catch (e) {
      Get.log('WebRTC: Error restarting ICE: $e');
      _logTransferState('ice_restart_failed', data: {
        'error': e.toString(),
      });
    }
  }

  List<String> _extractTurnUrls({required Map<String, dynamic> configOverride}) {
    final rawServers = configOverride['iceServers'];
    if (rawServers is! List) return const [];
    final urls = <String>[];

    for (final server in rawServers) {
      if (server is! Map) continue;
      final rawUrls = server['urls'];
      if (rawUrls is String) {
        if (rawUrls.startsWith('turn:') || rawUrls.startsWith('turns:')) {
          urls.add(rawUrls);
        }
        continue;
      }
      if (rawUrls is List) {
        for (final item in rawUrls) {
          if (item is String &&
              (item.startsWith('turn:') || item.startsWith('turns:'))) {
            urls.add(item);
          }
        }
      }
    }

    return urls;
  }

  String _describeTurnServerGroup(List<String> turnUrls) {
    if (turnUrls.isEmpty) return 'none';

    final normalizedUrls = turnUrls.map((url) => url.toLowerCase()).toList();
    final usesPrimaryCoturn = normalizedUrls
        .any((url) => url.contains('turn.sheershjaiswal.in'));
    final usesOpenRelay =
        normalizedUrls.any((url) => url.contains('openrelay.metered.ca'));

    if (usesPrimaryCoturn && usesOpenRelay) return 'mixed_primary_and_openrelay';
    if (usesPrimaryCoturn) return 'primary_coturn_only';
    if (usesOpenRelay) return 'openrelay_only';
    return 'custom_turn';
  }
}

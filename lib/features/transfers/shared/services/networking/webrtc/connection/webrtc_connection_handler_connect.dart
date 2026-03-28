part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerConnect on WebRTCManager {
  /// Starts a WebRTC connection to a target device.
  Future<void> startConnection(String targetDeviceId,
      {String? targetUserId,
      String? displayName,
      String? transferSessionId,
      bool forceRelay = false,
      bool allowPrivateHostCandidates = true,
      WebRTCConnectionProfile connectionProfile =
          WebRTCConnectionProfile.balanced}) async {
    if (transferSessionId == null || transferSessionId.isEmpty) {
      throw Exception('Transfer session is required for signaling');
    }
    final activeSessionId = _activeTransferSessionId;
    final hasLiveConnection = _peerConnection != null &&
        _peerConnection!.connectionState !=
            RTCPeerConnectionState.RTCPeerConnectionStateClosed;
    final hasOpenChannel =
        _dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen;

    if (activeSessionId == transferSessionId &&
        _remoteDeviceId == targetDeviceId &&
        hasLiveConnection &&
        hasOpenChannel) {
      Get.log('WebRTC: Reusing existing open connection to $targetDeviceId');
      _remoteDisplayName = displayName ?? _remoteDisplayName;
      _logTransferState('connect_reused_existing_channel',
          transferId: transferSessionId);
      return;
    }
    if (activeSessionId != null &&
        activeSessionId != transferSessionId &&
        hasLiveConnection) {
      _logTransferState('connect_blocked_active_session',
          transferId: transferSessionId,
          data: {
            'activeSessionId': activeSessionId,
            'targetDeviceId': targetDeviceId,
            'activeRemoteDeviceId': _remoteDeviceId,
            'dataChannelState': _dataChannel?.state?.toString(),
            'peerConnectionState': _peerConnection?.connectionState?.toString(),
          });
      throw StateError(
          'Cannot start transfer session $transferSessionId while session '
          '$activeSessionId is still active. Concurrent transfer sessions '
          'must use isolated peer connections.');
    }
    await _refreshTurnConfiguration();
    final config = _buildRtcConfiguration(
      connectionProfile: connectionProfile,
      forceRelay: forceRelay,
    );
    final turnUrls = _extractTurnUrls(configOverride: config);
    final turnServerGroup = _describeTurnServerGroup(turnUrls);
    final turnRegion = _resolveTurnRegion();
    _prepareConnectionAttemptState(
      targetDeviceId: targetDeviceId,
      targetUserId: targetUserId,
      displayName: displayName,
      transferSessionId: transferSessionId,
      allowPrivateHostCandidates: allowPrivateHostCandidates,
      forceRelay: forceRelay,
      connectionProfile: connectionProfile,
      turnServerGroup: turnServerGroup,
      turnUrls: turnUrls,
    );
    _logTransferState('connect_requested',
        transferId: transferSessionId,
        data: {
          'targetDeviceId': targetDeviceId,
          'targetUserId': targetUserId,
          'displayName': displayName,
          'forceRelay': forceRelay,
          'allowPrivateHostCandidates': allowPrivateHostCandidates,
          'turnServerGroup': turnServerGroup,
          'turnRegion': turnRegion,
          'turnUrlCount': turnUrls.length,
          'turnUrls': turnUrls,
        });
    await _createConnectionArtifacts(
      transferSessionId: transferSessionId,
      forceRelay: forceRelay,
      connectionProfile: connectionProfile,
      turnServerGroup: turnServerGroup,
      turnUrls: turnUrls,
    );
    await _sendOfferForCurrentConnection(
      transferSessionId: transferSessionId,
      forceRelay: forceRelay,
    );
  }

  /// Handles network changes and attempts ICE restart if connection is lost.
  Future<void> handleNetworkChange() async {
    if (_peerConnection != null) {
      final connectionState = _peerConnection!.iceConnectionState;
      if (connectionState ==
              RTCIceConnectionState.RTCIceConnectionStateDisconnected ||
          connectionState ==
              RTCIceConnectionState.RTCIceConnectionStateFailed) {
        if (_iceRestartInProgress) {
          Get.log('WebRTC: ICE restart already in progress, skipping retry');
          _logTransferState('ice_restart_skipped_in_progress');
          return;
        }
        Get.log('WebRTC: Network may be restored, attempting ICE restart');
        _logTransferState('ice_restart_requested');
        await _restartIce();
      }
    }
  }

  /// Restarts the ICE gathering process.
  Future<void> _restartIce() async {
    if (_peerConnection == null) return;
    if (_iceRestartInProgress) {
      Get.log('WebRTC: ICE restart already in progress');
      _logTransferState('ice_restart_skipped_in_progress');
      return;
    }

    _iceRestartInProgress = true;
    try {
      await _sendIceRestartOffer();
    } catch (e) {
      Get.log('WebRTC: Error restarting ICE: $e');
      _logTransferState('ice_restart_failed', data: {
        'error': e.toString(),
      });
    } finally {
      _iceRestartInProgress = false;
    }
  }

  List<String> _extractTurnUrls(
      {required Map<String, dynamic> configOverride}) {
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
    final bundledTurnUrls = _WebRTCManagerRtcConfiguration._defaultTurnUrls
        .map((url) => url.toLowerCase());
    final usesBundledTurn =
        normalizedUrls.any((url) => bundledTurnUrls.contains(url));
    final usesOpenRelay =
        normalizedUrls.any((url) => url.contains('openrelay.metered.ca'));

    if (usesBundledTurn && usesOpenRelay) {
      return 'mixed_bundled_and_openrelay';
    }
    if (usesBundledTurn) return 'bundled_turn_only';
    if (usesOpenRelay) return 'openrelay_only';
    return 'custom_turn';
  }
}

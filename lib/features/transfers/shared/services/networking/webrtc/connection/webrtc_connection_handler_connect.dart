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
    _throwIfTransferCancelled(transferSessionId);
    final session = _resolveSessionForTransfer(transferSessionId);
    final peerConnection = session.peerConnection;
    final peerState = peerConnection?.connectionState;
    final hasLiveConnection = peerConnection != null &&
        peerState != RTCPeerConnectionState.RTCPeerConnectionStateClosed &&
        peerState != RTCPeerConnectionState.RTCPeerConnectionStateFailed;
    final hasOpenChannel =
        session.dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen;
    if (session.remoteDeviceId == targetDeviceId &&
        hasLiveConnection &&
        hasOpenChannel) {
      Zap.log(
        'WebRTC: Reusing existing open connection to '
        '${TransferDiagnosticsPolicy.publicId(targetDeviceId)}',
      );
      session.remoteDisplayName = displayName ?? session.remoteDisplayName;
      if (_activeTransferSessionId == transferSessionId) {
        _remoteDisplayName = session.remoteDisplayName;
      }
      _logTransferState('connect_reused_existing_channel',
          transferId: transferSessionId);
      return;
    }
    if (hasConflictingSession(transferSessionId)) {
      final blockingSessionId = _blockingTransferSessionId(transferSessionId);
      final blockingSession = blockingSessionId == null
          ? null
          : _sessionStore.sessionFor(blockingSessionId);
      _logTransferState('connect_blocked_session_limit',
          transferId: transferSessionId,
          data: {
            'blockingSessionId': blockingSessionId,
            'maxConcurrentTransferSessions': maxConcurrentTransferSessions,
            'targetDeviceId': targetDeviceId,
            'blockingRemoteDeviceId': blockingSession?.remoteDeviceId,
            'dataChannelState': blockingSession?.dataChannel?.state?.toString(),
            'peerConnectionState':
                blockingSession?.peerConnection?.connectionState?.toString(),
          });
      throw StateError(
          'Cannot start transfer session $transferSessionId while session '
          '${blockingSessionId ?? 'unknown'} is still using the bounded '
          'WebRTC session pool.');
    }
    final connectionStopwatch = Stopwatch()..start();
    final turnConfigSnapshotAt = DateTime.now();
    final lastTurnConfigFetchAt = _lastTurnConfigFetchAt;
    final cachedTurnConfigAgeMs = lastTurnConfigFetchAt == null
        ? null
        : turnConfigSnapshotAt.difference(lastTurnConfigFetchAt).inMilliseconds;
    final turnConfigCacheHit = _turnConfigRefresh == null &&
        lastTurnConfigFetchAt != null &&
        turnConfigSnapshotAt.difference(lastTurnConfigFetchAt) <
            _WebRTCManagerTurnConfigurationRefresh._turnConfigCacheTtl;
    _logTransferState(
      'connect_turn_refresh_started',
      transferId: transferSessionId,
      data: buildWebRTCPhaseTelemetry(
        phase: 'connect_turn_refresh_started',
        elapsedMs: 0,
        cacheHit: turnConfigCacheHit,
        cacheAgeMs: cachedTurnConfigAgeMs,
        forceRelay: forceRelay,
        allowPrivateHostCandidates: allowPrivateHostCandidates,
        connectionProfile: connectionProfile.name,
      ),
    );
    final turnRefreshStopwatch = Stopwatch()..start();
    final routingMode =
        GetStorage().read<String>('connection_routing_mode') ?? 'automatic';
    await _refreshTurnForConnection(
        forceRelay: forceRelay, routingMode: routingMode);
    _throwIfTransferCancelled(transferSessionId);
    turnRefreshStopwatch.stop();
    final configBuildStopwatch = Stopwatch()..start();
    final config = _buildRtcConfiguration(
      connectionProfile: connectionProfile,
      forceRelay: forceRelay,
      includeTurnServers: routingMode != 'local_lan',
    );
    configBuildStopwatch.stop();
    final turnUrls = _extractTurnUrls(configOverride: config);
    final turnServerGroup = _describeTurnServerGroup(turnUrls);
    final turnRegion = _resolveTurnRegion();
    final iceCandidatePoolSize = config['iceCandidatePoolSize'] as int? ??
        webRtcIceCandidatePoolSizeForProfile(connectionProfile);
    _logTransferState(
      'connect_turn_refresh_completed',
      transferId: transferSessionId,
      data: buildWebRTCPhaseTelemetry(
        phase: 'connect_turn_refresh_completed',
        elapsedMs: turnRefreshStopwatch.elapsedMilliseconds,
        cacheHit: turnConfigCacheHit,
        cacheAgeMs: cachedTurnConfigAgeMs,
        turnServerGroup: turnServerGroup,
        turnRegion: turnRegion,
        turnUrlCount: turnUrls.length,
      ),
    );
    _logTransferState(
      'connect_configuration_built',
      transferId: transferSessionId,
      data: buildWebRTCPhaseTelemetry(
        phase: 'connect_configuration_built',
        elapsedMs: configBuildStopwatch.elapsedMilliseconds,
        turnServerGroup: turnServerGroup,
        turnRegion: turnRegion,
        turnUrlCount: turnUrls.length,
        iceCandidatePoolSize: iceCandidatePoolSize,
        iceTransportPolicy: config['iceTransportPolicy']?.toString(),
        forceRelay: forceRelay,
        allowPrivateHostCandidates: allowPrivateHostCandidates,
        connectionProfile: connectionProfile.name,
      ),
    );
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
    _logTransferState(
      'connect_requested',
      transferId: transferSessionId,
      data: {
        ...buildWebRTCPhaseTelemetry(
          phase: 'connect_requested',
          elapsedMs: connectionStopwatch.elapsedMilliseconds,
          cacheHit: turnConfigCacheHit,
          cacheAgeMs: cachedTurnConfigAgeMs,
          turnServerGroup: turnServerGroup,
          turnRegion: turnRegion,
          turnUrlCount: turnUrls.length,
          iceCandidatePoolSize: iceCandidatePoolSize,
          iceTransportPolicy: config['iceTransportPolicy']?.toString(),
          forceRelay: forceRelay,
          allowPrivateHostCandidates: allowPrivateHostCandidates,
          connectionProfile: connectionProfile.name,
        ),
        'targetDeviceId': targetDeviceId,
        'targetUserId': targetUserId,
        'turnRefreshElapsedMs': turnRefreshStopwatch.elapsedMilliseconds,
        'configBuildElapsedMs': configBuildStopwatch.elapsedMilliseconds,
      },
    );
    final artifactsStopwatch = Stopwatch()..start();
    _logTransferState(
      'connect_artifacts_started',
      transferId: transferSessionId,
      data: buildWebRTCPhaseTelemetry(
        phase: 'connect_artifacts_started',
        elapsedMs: 0,
        turnServerGroup: turnServerGroup,
        turnRegion: turnRegion,
        turnUrlCount: turnUrls.length,
        iceCandidatePoolSize: iceCandidatePoolSize,
        iceTransportPolicy: config['iceTransportPolicy']?.toString(),
        forceRelay: forceRelay,
        allowPrivateHostCandidates: allowPrivateHostCandidates,
        connectionProfile: connectionProfile.name,
      ),
    );
    await _createConnectionArtifacts(
      transferSessionId: transferSessionId,
      forceRelay: forceRelay,
      connectionProfile: connectionProfile,
      turnServerGroup: turnServerGroup,
      turnUrls: turnUrls,
      configuration: config,
    );
    _throwIfTransferCancelled(transferSessionId);
    artifactsStopwatch.stop();
    _logTransferState(
      'connect_artifacts_completed',
      transferId: transferSessionId,
      data: buildWebRTCPhaseTelemetry(
        phase: 'connect_artifacts_completed',
        elapsedMs: artifactsStopwatch.elapsedMilliseconds,
        turnServerGroup: turnServerGroup,
        turnRegion: turnRegion,
        turnUrlCount: turnUrls.length,
        iceCandidatePoolSize: iceCandidatePoolSize,
        iceTransportPolicy: config['iceTransportPolicy']?.toString(),
        forceRelay: forceRelay,
        allowPrivateHostCandidates: allowPrivateHostCandidates,
        connectionProfile: connectionProfile.name,
      ),
    );
    await _sendOfferForCurrentConnection(
      transferSessionId: transferSessionId,
      forceRelay: forceRelay,
    );
    _throwIfTransferCancelled(transferSessionId);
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
          Zap.log('WebRTC: ICE restart already in progress, skipping retry');
          _logTransferState('ice_restart_skipped_in_progress');
          return;
        }
        Zap.log('WebRTC: Network may be restored, attempting ICE restart');
        _logTransferState('ice_restart_requested');
        await _restartIce();
      }
    }
  }
  /// Restarts the ICE gathering process.
  /// Pass [forceRelay] = true to switch to relay-only candidates (e.g. when
  /// direct/srflx paths are confirmed to be stalled).
  Future<void> _restartIce({bool forceRelay = false}) async {
    if (_peerConnection == null) return;
    if (_iceRestartInProgress) {
      Zap.log('WebRTC: ICE restart already in progress');
      _logTransferState('ice_restart_skipped_in_progress');
      return;
    }
    _iceRestartInProgress = true;
    try {
      await _sendIceRestartOffer(forceRelay: forceRelay);
    } catch (e) {
      Zap.log('WebRTC: Error restarting ICE: $e');
      _logTransferState('ice_restart_failed', data: {
        'error': e.toString(),
        'forceRelay': forceRelay,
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

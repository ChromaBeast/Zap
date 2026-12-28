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
    if (_reuseOpenConnection(session, targetDeviceId, displayName,
        transferSessionId: transferSessionId)) {
      return;
    }
    _throwIfSessionPoolBlocked(transferSessionId, targetDeviceId);
    final connectionStopwatch = Stopwatch()..start();
    final prepared = await _prepareConnectConfiguration(
      transferSessionId,
      forceRelay: forceRelay,
      allowPrivateHostCandidates: allowPrivateHostCandidates,
      connectionProfile: connectionProfile,
    );
    _prepareConnectionAttemptState(
      targetDeviceId: targetDeviceId,
      targetUserId: targetUserId,
      displayName: displayName,
      transferSessionId: transferSessionId,
      allowPrivateHostCandidates: allowPrivateHostCandidates,
      forceRelay: forceRelay,
      connectionProfile: connectionProfile,
      turnServerGroup: prepared.turnServerGroup,
      turnUrls: prepared.turnUrls,
    );
    _logTransferState(
      'connect_requested',
      transferId: transferSessionId,
      data: {
        ...prepared.phase('connect_requested',
            elapsedMs: connectionStopwatch.elapsedMilliseconds,
            withCache: true),
        'targetDeviceId': targetDeviceId,
        'targetUserId': targetUserId,
        'turnRefreshElapsedMs': prepared.turnRefreshElapsedMs,
        'configBuildElapsedMs': prepared.configBuildElapsedMs,
      },
    );
    final artifactsStopwatch = Stopwatch()..start();
    _logTransferState(
      'connect_artifacts_started',
      transferId: transferSessionId,
      data: prepared.phase('connect_artifacts_started', elapsedMs: 0),
    );
    await _createConnectionArtifacts(
      transferSessionId: transferSessionId,
      forceRelay: forceRelay,
      connectionProfile: connectionProfile,
      turnServerGroup: prepared.turnServerGroup,
      turnUrls: prepared.turnUrls,
      configuration: prepared.config,
    );
    _throwIfTransferCancelled(transferSessionId);
    artifactsStopwatch.stop();
    _logTransferState(
      'connect_artifacts_completed',
      transferId: transferSessionId,
      data: prepared.phase('connect_artifacts_completed',
          elapsedMs: artifactsStopwatch.elapsedMilliseconds),
    );
    await _sendOfferForCurrentConnection(
      transferSessionId: transferSessionId,
      forceRelay: forceRelay,
    );
    _throwIfTransferCancelled(transferSessionId);
  }

  /// Keeps an already open channel to the same device. True when it did.
  bool _reuseOpenConnection(
    WebRTCTransferSession session,
    String targetDeviceId,
    String? displayName, {
    required String transferSessionId,
  }) {
    final peerConnection = session.peerConnection;
    final peerState = peerConnection?.connectionState;
    final hasLiveConnection = peerConnection != null &&
        peerState != RTCPeerConnectionState.RTCPeerConnectionStateClosed &&
        peerState != RTCPeerConnectionState.RTCPeerConnectionStateFailed;
    final hasOpenChannel =
        session.dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen;
    if (session.remoteDeviceId != targetDeviceId ||
        !hasLiveConnection ||
        !hasOpenChannel) {
      return false;
    }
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
    return true;
  }

  void _throwIfSessionPoolBlocked(
    String transferSessionId,
    String targetDeviceId,
  ) {
    if (!hasConflictingSession(transferSessionId)) return;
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

  /// Refreshes TURN credentials and builds the RTC configuration, logging each
  /// phase.
  Future<_ConnectPrepared> _prepareConnectConfiguration(
    String transferSessionId, {
    required bool forceRelay,
    required bool allowPrivateHostCandidates,
    required WebRTCConnectionProfile connectionProfile,
  }) async {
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
    final preferences = ConnectionPreferences();
    await _refreshTurnForConnection(
        forceRelay: forceRelay, preferences: preferences);
    _throwIfTransferCancelled(transferSessionId);
    turnRefreshStopwatch.stop();
    final configBuildStopwatch = Stopwatch()..start();
    final config = _buildRtcConfiguration(
      connectionProfile: connectionProfile,
      forceRelay: forceRelay,
      includeTurnServers: preferences.allowsRelay,
    );
    configBuildStopwatch.stop();
    final turnUrls = _extractTurnUrls(configOverride: config);
    final prepared = _ConnectPrepared(
      config: config,
      turnUrls: turnUrls,
      turnServerGroup: _describeTurnServerGroup(turnUrls),
      turnRegion: _resolveTurnRegion(),
      iceCandidatePoolSize: config['iceCandidatePoolSize'] as int? ??
          webRtcIceCandidatePoolSizeForProfile(connectionProfile),
      cacheHit: turnConfigCacheHit,
      cacheAgeMs: cachedTurnConfigAgeMs,
      forceRelay: forceRelay,
      allowPrivateHostCandidates: allowPrivateHostCandidates,
      connectionProfileName: connectionProfile.name,
      turnRefreshElapsedMs: turnRefreshStopwatch.elapsedMilliseconds,
      configBuildElapsedMs: configBuildStopwatch.elapsedMilliseconds,
    );
    _logTransferState(
      'connect_turn_refresh_completed',
      transferId: transferSessionId,
      data: buildWebRTCPhaseTelemetry(
        phase: 'connect_turn_refresh_completed',
        elapsedMs: prepared.turnRefreshElapsedMs,
        cacheHit: turnConfigCacheHit,
        cacheAgeMs: cachedTurnConfigAgeMs,
        turnServerGroup: prepared.turnServerGroup,
        turnRegion: prepared.turnRegion,
        turnUrlCount: turnUrls.length,
      ),
    );
    _logTransferState(
      'connect_configuration_built',
      transferId: transferSessionId,
      data: prepared.phase('connect_configuration_built',
          elapsedMs: prepared.configBuildElapsedMs),
    );
    return prepared;
  }

  /// Handles network changes and attempts ICE restart if connection is lost.
  Future<void> handleNetworkChange() async {
    if (_peerConnection != null) {
      final connectionState = _peerConnection!.iceConnectionState;
      if (connectionState ==
              RTCIceConnectionState.RTCIceConnectionStateDisconnected ||
          connectionState ==
              RTCIceConnectionState.RTCIceConnectionStateFailed) {
        if (_session.iceRestartInProgress) {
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
  ///
  /// [transferSessionId] is the session to restart. The active session can
  /// change under a caller whenever another peer's offer arrives, so anything
  /// that watches one session must name it.
  Future<void> _restartIce({
    bool forceRelay = false,
    String? transferSessionId,
  }) async {
    final sessionId = transferSessionId ?? _activeTransferSessionId;
    final session =
        sessionId == null ? _session : _sessionStore.sessionFor(sessionId);
    if (session == null || session.peerConnection == null) return;
    if (session.iceRestartInProgress) {
      Zap.log('WebRTC: ICE restart already in progress');
      _logTransferState('ice_restart_skipped_in_progress');
      return;
    }
    session.iceRestartInProgress = true;
    try {
      await _sendIceRestartOffer(
        session,
        transferSessionId: sessionId,
        forceRelay: forceRelay,
      );
    } catch (e) {
      Zap.log('WebRTC: Error restarting ICE: $e');
      _logTransferState('ice_restart_failed', data: {
        'error': e.toString(),
        'forceRelay': forceRelay,
      });
    } finally {
      session.iceRestartInProgress = false;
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

/// The TURN refresh and RTC configuration a connection attempt starts from.
class _ConnectPrepared {
  const _ConnectPrepared({
    required this.config,
    required this.turnUrls,
    required this.turnServerGroup,
    required this.turnRegion,
    required this.iceCandidatePoolSize,
    required this.cacheHit,
    required this.cacheAgeMs,
    required this.forceRelay,
    required this.allowPrivateHostCandidates,
    required this.connectionProfileName,
    required this.turnRefreshElapsedMs,
    required this.configBuildElapsedMs,
  });

  final Map<String, dynamic> config;
  final List<String> turnUrls;
  final String turnServerGroup;
  final String? turnRegion;
  final int iceCandidatePoolSize;
  final bool cacheHit;
  final int? cacheAgeMs;
  final bool forceRelay;
  final bool allowPrivateHostCandidates;
  final String connectionProfileName;
  final int turnRefreshElapsedMs;
  final int configBuildElapsedMs;

  /// Telemetry for [phase] with the TURN, ICE and routing fields, plus the
  /// TURN cache fields when [withCache].
  Map<String, dynamic> phase(
    String phase, {
    required int elapsedMs,
    bool withCache = false,
  }) {
    return buildWebRTCPhaseTelemetry(
      phase: phase,
      elapsedMs: elapsedMs,
      cacheHit: withCache ? cacheHit : null,
      cacheAgeMs: withCache ? cacheAgeMs : null,
      turnServerGroup: turnServerGroup,
      turnRegion: turnRegion,
      turnUrlCount: turnUrls.length,
      iceCandidatePoolSize: iceCandidatePoolSize,
      iceTransportPolicy: config['iceTransportPolicy']?.toString(),
      forceRelay: forceRelay,
      allowPrivateHostCandidates: allowPrivateHostCandidates,
      connectionProfile: connectionProfileName,
    );
  }
}

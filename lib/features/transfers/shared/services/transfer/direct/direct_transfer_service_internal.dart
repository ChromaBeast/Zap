part of 'direct_transfer_service.dart';

abstract interface class DirectTransferWebRTCClient {
  bool canReuseTransferSession({
    required String transferSessionId,
    required String targetDeviceId,
    String? targetUserId,
  });

  Future<void> closeTransferSession({
    required String transferSessionId,
    required String reason,
    bool keepWarm,
    bool preserveTransferSlot,
  });

  Future<void> waitForConnectionSlot({
    required String transferSessionId,
    int timeoutSeconds,
  });

  Future<void> startConnection(
    String targetDeviceId, {
    String? targetUserId,
    String? displayName,
    String? transferSessionId,
    bool forceRelay,
    bool allowPrivateHostCandidates,
    WebRTCConnectionProfile connectionProfile,
  });

  Future<void> waitUntilConnected({
    int timeoutSeconds,
    String? transferSessionId,
  });
}

class WebRTCDirectTransferClient implements DirectTransferWebRTCClient {
  final WebRTCManager _manager;

  WebRTCDirectTransferClient(this._manager);

  @override
  bool canReuseTransferSession({
    required String transferSessionId,
    required String targetDeviceId,
    String? targetUserId,
  }) {
    return _manager.canReuseTransferSession(
      transferSessionId: transferSessionId,
      targetDeviceId: targetDeviceId,
      targetUserId: targetUserId,
    );
  }

  @override
  Future<void> closeTransferSession({
    required String transferSessionId,
    required String reason,
    bool keepWarm = false,
    bool preserveTransferSlot = false,
  }) {
    return _manager.closeTransferSession(
      transferSessionId: transferSessionId,
      reason: reason,
      keepWarm: keepWarm,
      preserveTransferSlot: preserveTransferSlot,
    );
  }

  @override
  Future<void> waitForConnectionSlot({
    required String transferSessionId,
    int timeoutSeconds = 90,
  }) {
    return _manager.waitForConnectionSlot(
      transferSessionId: transferSessionId,
      timeoutSeconds: timeoutSeconds,
    );
  }

  @override
  Future<void> startConnection(
    String targetDeviceId, {
    String? targetUserId,
    String? displayName,
    String? transferSessionId,
    bool forceRelay = false,
    bool allowPrivateHostCandidates = true,
    WebRTCConnectionProfile connectionProfile =
        WebRTCConnectionProfile.balanced,
  }) {
    return _manager.startConnection(
      targetDeviceId,
      targetUserId: targetUserId,
      displayName: displayName,
      transferSessionId: transferSessionId,
      forceRelay: forceRelay,
      allowPrivateHostCandidates: allowPrivateHostCandidates,
      connectionProfile: connectionProfile,
    );
  }

  @override
  Future<void> waitUntilConnected({
    int timeoutSeconds = 30,
    String? transferSessionId,
  }) {
    return _manager.waitUntilConnected(
      timeoutSeconds: timeoutSeconds,
      transferSessionId: transferSessionId,
    );
  }
}

extension DirectTransferServiceInternal on DirectTransferService {
  Future<void> retainConnection({
    required DirectTransferTarget target,
    required DirectTransferConnection connection,
    Duration idleWindow = DirectTransferService._defaultWarmIdleWindow,
  }) async {
    _warmConnectionTimer?.cancel();
    _warmConnection = WarmDirectTransferConnection(
      target: target,
      connection: connection,
      expiresAt: DateTime.now().add(idleWindow),
    );
    _warmConnectionTimer = Timer(idleWindow, () {
      unawaited(closeConnection(
        connection: connection,
        reason: 'warm_session_expired',
      ));
    });
    await _webRTCClient.closeTransferSession(
      transferSessionId: connection.sessionId,
      reason: 'keep_warm',
      keepWarm: true,
    );
  }

  String _routeCacheKeyFor(
    DirectTransferTarget target, {
    required String? networkHintHash,
  }) =>
      '${target.recipientUid}::${target.recipientDeviceId}::${networkHintHash ?? 'no-network-hint'}';

  DirectTransferRouteCacheEntry? _cachedRouteEntryFor(
    DirectTransferTarget target, {
    String? networkHintHash,
  }) {
    final entry = _routeCache[
        _routeCacheKeyFor(target, networkHintHash: networkHintHash)];
    if (entry == null) return null;
    if (target.preference != DirectTransferPreference.auto) return null;
    if (!entry.matchesNetworkHint(networkHintHash)) return null;
    if (entry.isExpired(DirectTransferService._routeCacheTtl)) {
      _routeCache.remove(
        _routeCacheKeyFor(target, networkHintHash: networkHintHash),
      );
      return null;
    }
    return entry;
  }

  void _storeRouteCache({
    required DirectTransferTarget target,
    required DirectTransferRoutePlan routePlan,
    required DirectTransferAttemptPlan attempt,
    required String? networkHintHash,
  }) {
    if (target.preference != DirectTransferPreference.auto) return;
    _routeCache[_routeCacheKeyFor(target, networkHintHash: networkHintHash)] =
        DirectTransferRouteCacheEntry(
      recipientUid: target.recipientUid,
      recipientDeviceId: target.recipientDeviceId,
      networkHintHash: networkHintHash,
      sameLocalNetwork: routePlan.sameLocalNetwork,
      allowPrivateHostCandidates: attempt.allowPrivateHostCandidates,
      effectivePreference: routePlan.effectivePreference,
      connectionProfile: attempt.connectionProfile,
      forceRelay: attempt.forceRelay,
      recordedAt: DateTime.now(),
    );
  }

  Future<void> closeConnection({
    required DirectTransferConnection connection,
    required String reason,
  }) async {
    if (_warmConnection?.connection.sessionId == connection.sessionId) {
      _warmConnectionTimer?.cancel();
      _warmConnectionTimer = null;
      _warmConnection = null;
    }
    await _webRTCClient.closeTransferSession(
      transferSessionId: connection.sessionId,
      reason: reason,
    );
  }

  Future<DirectTransferConnection> _connectUsingPlan({
    required DirectTransferTarget target,
    required TransferSessionCreateResult sessionResult,
    required DirectTransferRoutePlan routePlan,
    required List<DirectTransferAttemptPlan> attempts,
    required String? networkHintHash,
    required DirectTransferStatusCallback onStatus,
    required DirectTransferEventCallback? onEvent,
  }) async {
    Object? lastError;
    var attemptIndex = 0;
    for (final attempt in attempts) {
      try {
        onStatus(attempt.status);
        final connection = await _connectAttempt(
          target: target,
          sessionResult: sessionResult,
          routePlan: routePlan,
          attempt: attempt,
          fallbackUsed: attemptIndex > 0,
          fallbackChain: attempts.map((item) {
            return item.forceRelay
                ? TransferConnectionSubtype.webrtcRelay
                : TransferConnectionSubtype.webrtcDirect;
          }).toList(growable: false),
          onEvent: onEvent,
        );
        _storeRouteCache(
          target: target,
          routePlan: routePlan,
          attempt: attempt,
          networkHintHash: networkHintHash,
        );
        onEvent?.call(
          'route_cache_stored',
          data: {
            'targetUid': target.recipientUid,
            'targetDeviceId': target.recipientDeviceId,
            'forceRelay': attempt.forceRelay,
            'connectionProfile': attempt.connectionProfile.name,
            'sameLocalNetwork': routePlan.sameLocalNetwork,
          },
        );
        return connection;
      } on WebRTCTransferCancelledException {
        await _webRTCClient.closeTransferSession(
          transferSessionId: sessionResult.transferId,
          reason: 'attempt_cancelled',
          preserveTransferSlot: true,
        );
        rethrow;
      } catch (error) {
        lastError = error;
        await _webRTCClient.closeTransferSession(
          transferSessionId: sessionResult.transferId,
          reason: 'attempt_failed',
          preserveTransferSlot: true,
        );
      }
      attemptIndex += 1;
    }

    throw lastError ?? TimeoutException('Connection timed out. Please retry.');
  }

  Future<DirectTransferConnection?> _tryReuseWarmConnection(
    DirectTransferTarget target,
    DirectTransferEventCallback? onEvent,
  ) async {
    final warmConnection = _warmConnection;
    if (warmConnection == null) return null;
    if (warmConnection.isExpired ||
        warmConnection.target.recipientUid != target.recipientUid ||
        warmConnection.target.recipientDeviceId != target.recipientDeviceId ||
        !_webRTCClient.canReuseTransferSession(
          transferSessionId: warmConnection.connection.sessionId,
          targetDeviceId: target.recipientDeviceId,
          targetUserId: target.recipientUid,
        )) {
      onEvent?.call(
        'webrtc_reused_warm_session_failed',
        data: {
          'targetUid': target.recipientUid,
          'targetDeviceId': target.recipientDeviceId,
          'expired': warmConnection.isExpired,
        },
      );
      await closeConnection(
        connection: warmConnection.connection,
        reason: 'warm_session_mismatch',
      );
      return null;
    }
    onEvent?.call('webrtc_reused_warm_session', data: {
      'sessionId': warmConnection.connection.sessionId,
      'targetUid': target.recipientUid,
      'targetDeviceId': target.recipientDeviceId,
      'expiresAt': warmConnection.expiresAt.toIso8601String(),
    });
    return warmConnection.connection;
  }

  Future<TransferSessionCreateResult> _createSessionResult({
    required DirectTransferTarget target,
    required String senderDeviceId,
    required Stopwatch stopwatch,
    DirectTransferEventCallback? onEvent,
  }) async {
    final sessionResult =
        await _sessionReservationService.consumeOrCreateSession(
      recipientUid: target.recipientUid,
      recipientDeviceId: target.recipientDeviceId,
      senderDeviceId: senderDeviceId,
    );
    stopwatch.stop();
    onEvent?.call('session_created', data: {
      'sessionId': sessionResult.transferId,
      'targetUid': target.recipientUid,
      'targetDeviceId': target.recipientDeviceId,
      'senderDeviceId': senderDeviceId,
      'elapsedMs': stopwatch.elapsedMilliseconds,
      'networkHintHash': sessionResult.sessionRecord?.networkHintHash,
    });
    return sessionResult;
  }

  Future<DirectTransferConnection> _connectAttempt({
    required DirectTransferTarget target,
    required TransferSessionCreateResult sessionResult,
    required DirectTransferRoutePlan routePlan,
    required DirectTransferAttemptPlan attempt,
    required bool fallbackUsed,
    required List<String> fallbackChain,
    DirectTransferEventCallback? onEvent,
  }) async {
    final slotStopwatch = Stopwatch()..start();
    await _webRTCClient.waitForConnectionSlot(
      transferSessionId: sessionResult.transferId,
      timeoutSeconds: 90,
    );
    slotStopwatch.stop();
    onEvent?.call('webrtc_slot_acquired', data: {
      'sessionId': sessionResult.transferId,
      'elapsedMs': slotStopwatch.elapsedMilliseconds,
    });
    await _webRTCClient.startConnection(
      target.recipientDeviceId,
      targetUserId: target.recipientUid,
      transferSessionId: sessionResult.transferId,
      forceRelay: attempt.forceRelay,
      allowPrivateHostCandidates: attempt.allowPrivateHostCandidates,
      connectionProfile: attempt.connectionProfile,
    );
    final connectStopwatch = Stopwatch()..start();
    await _webRTCClient.waitUntilConnected(
      timeoutSeconds: 45,
      transferSessionId: sessionResult.transferId,
    );
    connectStopwatch.stop();
    final setupLatencyMs =
        slotStopwatch.elapsedMilliseconds + connectStopwatch.elapsedMilliseconds;
    onEvent?.call('webrtc_connected', data: {
      'sessionId': sessionResult.transferId,
      'forceRelay': attempt.forceRelay,
      'connectionProfile': attempt.connectionProfile.name,
      'elapsedMs': connectStopwatch.elapsedMilliseconds,
      'setupLatencyMs': setupLatencyMs,
    });
    return DirectTransferConnection(
      sessionId: sessionResult.transferId,
      sameLocalNetwork: routePlan.sameLocalNetwork,
      allowPrivateHostCandidates: attempt.allowPrivateHostCandidates,
      effectivePreference: routePlan.effectivePreference,
      connectionProfile: attempt.connectionProfile,
      sessionResult: sessionResult,
      routeKind: routePlan.sameLocalNetwork
          ? TransferRouteKind.lan
          : TransferRouteKind.remote,
      connectionSubtype: attempt.forceRelay
          ? TransferConnectionSubtype.webrtcRelay
          : TransferConnectionSubtype.webrtcDirect,
      fallbackUsed: fallbackUsed,
      fallbackChain: fallbackChain,
      setupLatencyMs: setupLatencyMs,
    );
  }
}

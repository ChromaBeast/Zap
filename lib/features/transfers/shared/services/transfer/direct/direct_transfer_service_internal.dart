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
}

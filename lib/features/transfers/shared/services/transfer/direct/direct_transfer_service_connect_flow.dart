part of 'direct_transfer_service.dart';

extension DirectTransferServiceConnectFlow on DirectTransferService {
  /// Connects with the cached route plan; null when there is none or it went
  /// stale, in which case the route is planned afresh.
  Future<DirectTransferConnection?> _tryCachedRoute({
    required DirectTransferTarget target,
    required TransferSessionCreateResult sessionResult,
    required DirectTransferRouteCacheEntry? cachedEntry,
    required bool hadCachedEntry,
    required String cacheKey,
    required String? networkHintHash,
    required DirectTransferStatusCallback onStatus,
    required DirectTransferEventCallback? onEvent,
  }) async {
    if (cachedEntry == null) {
      onEvent?.call(
        'route_cache_miss',
        data: {
          'targetUid': target.recipientUid,
          'targetDeviceId': target.recipientDeviceId,
          'reason': target.preference == DirectTransferPreference.auto
              ? (hadCachedEntry ? 'expired' : 'empty')
              : 'preference_override',
        },
      );
      return null;
    }
    onEvent?.call(
      'route_cache_hit',
      data: {
        'targetUid': target.recipientUid,
        'targetDeviceId': target.recipientDeviceId,
        'cachedAt': cachedEntry.recordedAt.toIso8601String(),
        'sameLocalNetwork': cachedEntry.sameLocalNetwork,
        'connectionProfile': cachedEntry.connectionProfile.name,
        'effectivePreference': cachedEntry.effectivePreference.name,
        'forceRelay': cachedEntry.forceRelay,
        'networkHintHash': cachedEntry.networkHintHash,
      },
    );
    try {
      return await _connectUsingPlan(
        target: target,
        sessionResult: sessionResult,
        routePlan: cachedEntry.routePlan,
        attempts: buildDirectTransferAttemptsForPlan(
          routePlan: cachedEntry.routePlan,
          overrideMode: _transportOverrideService.overrideMode,
          cachedEntry: cachedEntry,
        ),
        networkHintHash: networkHintHash,
        onStatus: onStatus,
        onEvent: onEvent,
      );
    } catch (error) {
      _routeCache.remove(cacheKey);
      onEvent?.call(
        'route_cache_stale',
        data: {
          'targetUid': target.recipientUid,
          'targetDeviceId': target.recipientDeviceId,
          'error': error.toString(),
        },
      );
      onEvent?.call(
        'route_cache_miss',
        data: {
          'targetUid': target.recipientUid,
          'targetDeviceId': target.recipientDeviceId,
          'reason': 'stale_after_hit',
        },
      );
      return null;
    }
  }

  Future<DirectTransferRoutePlan> _resolveRoutePlan(
    DirectTransferTarget target,
    DirectTransferEventCallback? onEvent,
  ) async {
    final isSameAccount = _authService.currentUser?.uid == target.recipientUid;
    if (isSameAccount) {
      await _deviceService.refreshNetworkContext(syncToDatabase: false);
    }
    final routePlanStopwatch = Stopwatch()..start();
    onEvent?.call(
      'route_plan_started',
      data: {
        'targetUid': target.recipientUid,
        'targetDeviceId': target.recipientDeviceId,
        'preference': target.preference.name,
      },
    );
    final routePlan = await resolveDirectTransferRoutePlan(
      target: target,
      authService: _authService,
      deviceService: _deviceService,
      overrideMode: _transportOverrideService.overrideMode,
    );
    routePlanStopwatch.stop();
    onEvent?.call(
      'route_plan_resolved',
      data: {
        'targetUid': target.recipientUid,
        'targetDeviceId': target.recipientDeviceId,
        'sameLocalNetwork': routePlan.sameLocalNetwork,
        'allowPrivateHostCandidates': routePlan.allowPrivateHostCandidates,
        'effectivePreference': routePlan.effectivePreference.name,
        'connectionProfile': routePlan.connectionProfile.name,
        'elapsedMs': routePlanStopwatch.elapsedMilliseconds,
      },
    );
    return routePlan;
  }

  Future<TransferSessionCreateResult> _startSessionCreate({
    required DirectTransferTarget target,
    required String senderDeviceId,
    required Stopwatch stopwatch,
    required DirectTransferEventCallback? onEvent,
  }) {
    onEvent?.call(
      'session_create_started',
      data: {
        'targetUid': target.recipientUid,
        'targetDeviceId': target.recipientDeviceId,
      },
    );
    return _createSessionResult(
      target: target,
      senderDeviceId: senderDeviceId,
      stopwatch: stopwatch,
      onEvent: onEvent,
    );
  }
}

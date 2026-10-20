part of 'direct_transfer_service.dart';

extension DirectTransferServiceInternalConnect on DirectTransferService {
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
    // Reuse transfers ownership from the idle cache to the active caller.
    // Its old idle deadline must not close a transfer that is now in flight.
    _warmConnectionTimer?.cancel();
    _warmConnectionTimer = null;
    _warmConnection = null;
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
      friendRequestId: target.friendRequestId,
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
    // STUN-first: fail fast on direct so relay starts quickly; relay keeps
    // the full timeout since it is the last resort.
    final hasRelayFallback = fallbackChain.contains(
      TransferConnectionSubtype.webrtcRelay,
    );
    final connectTimeoutSeconds =
        (!attempt.forceRelay && hasRelayFallback) ? 6 : 30;
    await _webRTCClient.waitUntilConnected(
      timeoutSeconds: connectTimeoutSeconds,
      transferSessionId: sessionResult.transferId,
    );
    connectStopwatch.stop();
    final setupLatencyMs = slotStopwatch.elapsedMilliseconds +
        connectStopwatch.elapsedMilliseconds;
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

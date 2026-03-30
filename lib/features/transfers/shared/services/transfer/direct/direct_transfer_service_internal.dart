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
    Duration idleWindow = const Duration(seconds: 15),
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
    });
    return warmConnection.connection;
  }

  Future<TransferSessionCreateResult> _createSessionResult({
    required DirectTransferTarget target,
    required String senderDeviceId,
    required Stopwatch stopwatch,
    DirectTransferEventCallback? onEvent,
  }) async {
    final sessionResult = await _sessionService.createSessionResult(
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
    });
    return sessionResult;
  }

  Future<DirectTransferConnection> _connectAttempt({
    required DirectTransferTarget target,
    required TransferSessionCreateResult sessionResult,
    required DirectTransferRoutePlan routePlan,
    required DirectTransferAttemptPlan attempt,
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
    onEvent?.call('webrtc_connected', data: {
      'sessionId': sessionResult.transferId,
      'forceRelay': attempt.forceRelay,
      'connectionProfile': attempt.connectionProfile.name,
      'elapsedMs': connectStopwatch.elapsedMilliseconds,
    });
    return DirectTransferConnection(
      sessionId: sessionResult.transferId,
      sameLocalNetwork: routePlan.sameLocalNetwork,
      allowPrivateHostCandidates: attempt.allowPrivateHostCandidates,
      effectivePreference: routePlan.effectivePreference,
      connectionProfile: attempt.connectionProfile,
      sessionResult: sessionResult,
    );
  }
}

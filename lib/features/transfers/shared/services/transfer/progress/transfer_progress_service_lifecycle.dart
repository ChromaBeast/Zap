part of 'transfer_progress_service.dart';

extension TransferProgressServiceLifecycle on TransferProgressService {
  Future<void> markAccepted(String transferId) {
    return _updateOwnRuntime(transferId, {
      'stage': TransferRuntimeStage.accepted,
      'status': TransferProgressStatus.pending,
      'senderState': TransferRuntimeEndpointState.accepted,
      'updatedAt': ServerValue.timestamp,
    });
  }

  Future<void> markConnecting(
    String transferId, {
    String? routeKind,
    String? connectionSubtype,
    bool? fallbackUsed,
    List<String>? fallbackChain,
    int? setupLatencyMs,
    String? authorizationMode,
    String? verificationState,
    String? verificationDetail,
    String? encryptionMode,
    String? tuningProfile,
  }) {
    _markTransferActive(transferId);
    return _updateOwnRuntime(transferId, {
      'stage': TransferRuntimeStage.connecting,
      'status': TransferProgressStatus.pending,
      'senderState': TransferRuntimeEndpointState.connecting,
      if (routeKind != null) 'routeKind': routeKind,
      if (connectionSubtype != null) 'connectionSubtype': connectionSubtype,
      if (fallbackUsed != null) 'fallbackUsed': fallbackUsed,
      if (fallbackChain != null) 'fallbackChain': fallbackChain,
      if (setupLatencyMs != null) 'setupLatencyMs': setupLatencyMs,
      if (authorizationMode != null) 'authorizationMode': authorizationMode,
      if (verificationState != null)
        'identityVerificationState': verificationState,
      if (verificationDetail != null) 'verificationDetail': verificationDetail,
      if (encryptionMode != null) 'encryptionMode': encryptionMode,
      if (tuningProfile != null) 'tuningProfile': tuningProfile,
      'updatedAt': ServerValue.timestamp,
    });
  }

  Future<void> updateProgress(
    String transferId,
    double progress, {
    int? bytesTransferred,
    int? totalBytes,
    String? routeKind,
    String? connectionSubtype,
    bool? fallbackUsed,
    List<String>? fallbackChain,
    int? setupLatencyMs,
    double? averageThroughputKbps,
    String? authorizationMode,
    String? verificationState,
    String? verificationDetail,
    String? encryptionMode,
    String? tuningProfile,
  }) async {
    final uid = _resolvedAuthService.currentUser?.uid;
    if (uid == null) return;
    _markTransferActive(transferId);

    final now = DateTime.now().millisecondsSinceEpoch;
    final resolvedTotalBytes =
        totalBytes ?? _knownFileSizes[transferId] ?? bytesTransferred ?? 0;
    final resolvedTransferred = bytesTransferred ??
        (resolvedTotalBytes <= 0 ? 0 : (resolvedTotalBytes * progress).round());

    if (!_throttleGate.shouldWrite(transferId, progress, nowMs: now)) {
      _recordThrottledUiSnapshot(
        transferId,
        progress,
        nowMs: now,
        transferredBytes: resolvedTransferred,
        totalBytes: resolvedTotalBytes,
      );
      return;
    }

    // Speed sampling only when we are about to write to RTDB
    final progressSnapshot = recordProgressSnapshot(
      transferId: transferId,
      transferredBytes: resolvedTransferred,
      totalBytes: resolvedTotalBytes,
      nowMs: now,
    );
    _throttleGate.recordWrite(transferId, progress, nowMs: now);

    await _writeRuntime(
      'transfers/$uid/$transferId',
      _progressPayload(
        progress,
        resolvedTransferred: resolvedTransferred,
        resolvedTotalBytes: resolvedTotalBytes,
        progressSnapshot: progressSnapshot,
        routeKind: routeKind,
        connectionSubtype: connectionSubtype,
        fallbackUsed: fallbackUsed,
        fallbackChain: fallbackChain,
        setupLatencyMs: setupLatencyMs,
        averageThroughputKbps: averageThroughputKbps,
        authorizationMode: authorizationMode,
        verificationState: verificationState,
        verificationDetail: verificationDetail,
        encryptionMode: encryptionMode,
        tuningProfile: tuningProfile,
      ),
    );
    // Skip the keepalive on the final update: the session is finalized and
    // released around now, so the server would answer not-found.
    if (progress < 1.0) _scheduleSessionKeepAlive(transferId);
    if (progress >= 1.0) {
      // Delegate to markDone() so the RTDB node reaches progress=1.0 and
      // the receiver watcher can observe the terminal state correctly.
      // markDone() handles _markTransferInactive, throttle clear, and cleanup.
      await markDone(transferId);
    }
  }

  /// Still emits a UI snapshot on the lighter UI cadence (≥100 ms) when the
  /// remote write is throttled.
  void _recordThrottledUiSnapshot(
    String transferId,
    double progress, {
    required int nowMs,
    required int transferredBytes,
    required int totalBytes,
  }) {
    if (!_throttleGate.shouldUpdateUi(transferId, progress, nowMs: nowMs)) {
      return;
    }
    _throttleGate.recordUiUpdate(transferId, nowMs: nowMs);
    recordProgressSnapshot(
      transferId: transferId,
      transferredBytes: transferredBytes,
      totalBytes: totalBytes,
      nowMs: nowMs,
    );
  }

  Map<String, Object?> _progressPayload(
    double progress, {
    required int resolvedTransferred,
    required int resolvedTotalBytes,
    required TransferProgressSnapshot progressSnapshot,
    String? routeKind,
    String? connectionSubtype,
    bool? fallbackUsed,
    List<String>? fallbackChain,
    int? setupLatencyMs,
    double? averageThroughputKbps,
    String? authorizationMode,
    String? verificationState,
    String? verificationDetail,
    String? encryptionMode,
    String? tuningProfile,
  }) {
    return {
      'progress': progress >= 1.0 ? 1.0 : progress,
      'status': progress >= 1.0
          ? TransferProgressStatus.done
          : TransferProgressStatus.transferring,
      'stage': progress >= 1.0
          ? TransferRuntimeStage.finalizing
          : TransferRuntimeStage.transferring,
      'bytesTransferred': resolvedTransferred,
      'totalBytes': resolvedTotalBytes,
      'currentSpeedBps': progressSnapshot.currentSpeedBps,
      'averageSpeedBps': progressSnapshot.averageSpeedBps,
      'estimatedSecondsRemaining': progressSnapshot.estimatedSecondsRemaining,
      'percentComplete': progressSnapshot.percentComplete,
      if (routeKind != null) 'routeKind': routeKind,
      if (connectionSubtype != null) 'connectionSubtype': connectionSubtype,
      if (fallbackUsed != null) 'fallbackUsed': fallbackUsed,
      if (fallbackChain != null) 'fallbackChain': fallbackChain,
      if (setupLatencyMs != null) 'setupLatencyMs': setupLatencyMs,
      'averageThroughputKbps':
          averageThroughputKbps ?? progressSnapshot.averageSpeedBps / 1024,
      if (authorizationMode != null) 'authorizationMode': authorizationMode,
      if (verificationState != null)
        'identityVerificationState': verificationState,
      if (verificationDetail != null) 'verificationDetail': verificationDetail,
      if (encryptionMode != null) 'encryptionMode': encryptionMode,
      if (tuningProfile != null) 'tuningProfile': tuningProfile,
      'senderState': progress >= 1.0
          ? TransferRuntimeEndpointState.finalizing
          : TransferRuntimeEndpointState.transferring,
      'updatedAt': ServerValue.timestamp,
    };
  }

  Future<void> markDone(String transferId) async {
    final uid = _resolvedAuthService.currentUser?.uid;
    if (uid == null) return;
    _markTransferInactive(transferId);
    await _markCompleted(
      senderUid: uid,
      transferId: transferId,
    );
    _throttleGate.clear(transferId);
    _transferSessionService.clearKeepAliveState(transferId);
    _scheduleCleanup(uid, transferId);
  }

  Future<void> markSkipped(
    String transferId, {
    String? detail,
  }) async {
    final uid = _resolvedAuthService.currentUser?.uid;
    if (uid == null) return;
    _markTransferInactive(transferId);
    await _markCompleted(
      senderUid: uid,
      transferId: transferId,
      completionReason: 'skipped',
      terminalDetail: detail,
    );
    _throttleGate.clear(transferId);
    _transferSessionService.clearKeepAliveState(transferId);
    _scheduleCleanup(uid, transferId);
  }

  Future<void> markCancelled(
    String transferId, {
    String actor = 'sender',
  }) async {
    final uid = _resolvedAuthService.currentUser?.uid;
    if (uid == null) return;
    _markTransferInactive(transferId);
    await _markTerminalState(
      senderUid: uid,
      transferId: transferId,
      status: TransferProgressStatus.cancelled,
      stage: TransferRuntimeStage.cancelled,
      senderState: TransferRuntimeEndpointState.cancelled,
      receiverState: TransferRuntimeEndpointState.cancelled,
      cancelledBy: actor,
    );
    _throttleGate.clear(transferId);
    _transferSessionService.clearKeepAliveState(transferId);
    _scheduleCleanup(uid, transferId);
  }

  Future<void> markFailed(
    String transferId,
    String reason, {
    String actor = 'sender',
  }) async {
    final uid = _resolvedAuthService.currentUser?.uid;
    if (uid == null) return;
    _markTransferInactive(transferId);
    await _markFailure(
      senderUid: uid,
      transferId: transferId,
      failureReason: reason,
      failedState: TransferRuntimeEndpointState.failed,
      cancelledBy: actor,
    );
    _throttleGate.clear(transferId);
    _transferSessionService.clearKeepAliveState(transferId);
    _scheduleCleanup(uid, transferId);
  }
}

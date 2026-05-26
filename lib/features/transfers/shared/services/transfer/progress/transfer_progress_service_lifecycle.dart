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

    final now = DateTime.now().millisecondsSinceEpoch;
    final resolvedTotalBytes =
        totalBytes ?? _knownFileSizes[transferId] ?? bytesTransferred ?? 0;
    final resolvedTransferred = bytesTransferred ??
        (resolvedTotalBytes <= 0 ? 0 : (resolvedTotalBytes * progress).round());
    final progressSnapshot = recordProgressSnapshot(
      transferId: transferId,
      transferredBytes: resolvedTransferred,
      totalBytes: resolvedTotalBytes,
    );

    if (!_throttleGate.shouldWrite(
      transferId,
      progress,
      nowMs: now,
    )) {
      return;
    }

    _throttleGate.recordWrite(
      transferId,
      progress,
      nowMs: now,
    );

    await _db.ref('transfers/$uid/$transferId').update({
      'progress': progress >= 1.0 ? 0.99 : progress,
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
    });
    _scheduleSessionKeepAlive(transferId);
    if (progress >= 1.0) {
      _throttleGate.clear(transferId);
      _transferSessionService.clearKeepAliveState(transferId);
      clearProgressSnapshot(transferId);
    }
  }

  Future<void> markReceiverAccepted({
    required String senderUid,
    required String transferId,
  }) {
    return _updateRuntimeForSender(senderUid, transferId, {
      'receiverState': TransferRuntimeEndpointState.accepted,
      'stage': TransferRuntimeStage.accepted,
      'updatedAt': ServerValue.timestamp,
    });
  }

  Future<void> markReceiverReceiving({
    required String senderUid,
    required String transferId,
  }) {
    return _updateRuntimeForSender(senderUid, transferId, {
      'receiverState': TransferRuntimeEndpointState.transferring,
      'updatedAt': ServerValue.timestamp,
    });
  }

  Future<void> markReceiverFinalizing({
    required String senderUid,
    required String transferId,
  }) {
    return _updateRuntimeForSender(senderUid, transferId, {
      'progress': 0.99,
      'status': TransferProgressStatus.done,
      'stage': TransferRuntimeStage.finalizing,
      'receiverState': TransferRuntimeEndpointState.finalizing,
      'updatedAt': ServerValue.timestamp,
    });
  }

  Future<void> markDone(String transferId) async {
    final uid = _resolvedAuthService.currentUser?.uid;
    if (uid == null) return;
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

  Future<void> markReceiverCompleted({
    required String senderUid,
    required String transferId,
  }) {
    return _markCompleted(senderUid: senderUid, transferId: transferId);
  }

  Future<void> markReceiverSkipped({
    required String senderUid,
    required String transferId,
    String? detail,
  }) {
    return _markCompleted(
      senderUid: senderUid,
      transferId: transferId,
      completionReason: 'skipped',
      terminalDetail: detail,
    );
  }

  Future<void> markCancelled(
    String transferId, {
    String actor = 'sender',
  }) async {
    final uid = _resolvedAuthService.currentUser?.uid;
    if (uid == null) return;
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

  Future<void> markReceiverCancelled({
    required String senderUid,
    required String transferId,
    required String actor,
  }) {
    return _markTerminalState(
      senderUid: senderUid,
      transferId: transferId,
      status: TransferProgressStatus.cancelled,
      stage: TransferRuntimeStage.cancelled,
      senderState: TransferRuntimeEndpointState.cancelled,
      receiverState: TransferRuntimeEndpointState.cancelled,
      cancelledBy: actor,
    );
  }

  Future<void> markFailed(
    String transferId,
    String reason, {
    String actor = 'sender',
  }) async {
    final uid = _resolvedAuthService.currentUser?.uid;
    if (uid == null) return;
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

  Future<void> markReceiverFailed({
    required String senderUid,
    required String transferId,
    required String reason,
  }) {
    return _markFailure(
      senderUid: senderUid,
      transferId: transferId,
      failureReason: reason,
      failedState: TransferRuntimeEndpointState.failed,
    );
  }
}

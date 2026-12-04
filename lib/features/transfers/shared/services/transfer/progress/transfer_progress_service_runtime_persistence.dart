part of 'transfer_progress_service.dart';

extension TransferProgressServiceRuntimePersistence on TransferProgressService {
  void _scheduleSessionKeepAlive(String transferId) {
    unawaited(_transferSessionService.keepAliveActiveSession(transferId));
  }

  void _scheduleCleanup(String uid, String transferId) {
    _cancelScheduledCleanup(transferId);
    _cleanupTimers[transferId] =
        Timer(TransferProgressService.defaultTerminalRetention, () {
      _cleanupTimers.remove(transferId);
      unawaited(_removeRuntime('transfers/$uid/$transferId'));
    });
  }

  /// A retry reuses its transfer id, so the previous attempt's pending
  /// cleanup must not delete the node the retry has just created.
  void _cancelScheduledCleanup(String transferId) {
    _cleanupTimers.remove(transferId)?.cancel();
  }

  Future<void> _removeRuntime(String path) async {
    try {
      await _db.ref(path).remove();
    } catch (error) {
      if (!isPermissionDeniedReadError(error)) rethrow;
      Zap.log('TransferProgress: cleanup rejected for $path: $error');
    }
  }

  /// Runtime writes mirror transfer state and are mostly fire-and-forget.
  /// RTDB reports a write that fails `.validate` as permission-denied, which
  /// is what an `update()` on a missing node does (it lacks `recipientUid`).
  /// Drop those instead of surfacing them as uncaught zone errors.
  Future<void> _writeRuntime(String path, Map<String, Object?> data) async {
    try {
      await _db.ref(path).update(data);
    } catch (error) {
      if (!isPermissionDeniedReadError(error)) rethrow;
      Zap.log('TransferProgress: write rejected for $path: $error');
    }
  }

  Future<void> _updateOwnRuntime(
    String transferId,
    Map<String, Object?> data,
  ) async {
    final uid = _resolvedAuthService.currentUser?.uid;
    if (uid == null) return;
    await _writeRuntime('transfers/$uid/$transferId', data);
  }

  Future<void> _updateRuntimeForSender(
    String senderUid,
    String transferId,
    Map<String, Object?> data,
  ) {
    return _writeRuntime(
      'transfers/$senderUid/$transferId',
      Map<String, Object?>.from(data),
    );
  }

  Future<void> _markCompleted({
    required String senderUid,
    required String transferId,
    String? completionReason,
    String? terminalDetail,
  }) {
    return _updateRuntimeForSender(senderUid, transferId, {
      'progress': 1.0,
      'status': TransferProgressStatus.done,
      'stage': TransferRuntimeStage.completed,
      'receiverState': TransferRuntimeEndpointState.completed,
      'senderState': TransferRuntimeEndpointState.completed,
      'completedAt': ServerValue.timestamp,
      if (completionReason != null) 'completionReason': completionReason,
      if (terminalDetail != null) 'terminalDetail': terminalDetail,
      'updatedAt': ServerValue.timestamp,
      'retentionUntil': DateTime.now()
          .add(TransferProgressService.defaultTerminalRetention)
          .millisecondsSinceEpoch,
    });
  }

  Future<void> _markFailure({
    required String senderUid,
    required String transferId,
    required String failureReason,
    required String failedState,
    String? cancelledBy,
  }) {
    return _updateRuntimeForSender(senderUid, transferId, {
      'status': TransferProgressStatus.failed,
      'stage': TransferRuntimeStage.failed,
      'senderState': failedState,
      'receiverState': failedState,
      'failureReason': failureReason,
      if (cancelledBy != null) 'cancelledBy': cancelledBy,
      'updatedAt': ServerValue.timestamp,
      'retentionUntil': DateTime.now()
          .add(TransferProgressService.defaultTerminalRetention)
          .millisecondsSinceEpoch,
    });
  }

  Future<void> _markTerminalState({
    required String senderUid,
    required String transferId,
    required String status,
    required String stage,
    required String senderState,
    required String receiverState,
    String? cancelledBy,
  }) {
    return _updateRuntimeForSender(senderUid, transferId, {
      'status': status,
      'stage': stage,
      'senderState': senderState,
      'receiverState': receiverState,
      if (cancelledBy != null) 'cancelledBy': cancelledBy,
      'updatedAt': ServerValue.timestamp,
      'retentionUntil': DateTime.now()
          .add(TransferProgressService.defaultTerminalRetention)
          .millisecondsSinceEpoch,
    });
  }
}

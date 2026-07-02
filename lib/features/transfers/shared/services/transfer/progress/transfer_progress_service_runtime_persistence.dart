part of 'transfer_progress_service.dart';

extension TransferProgressServiceRuntimePersistence on TransferProgressService {
  void _scheduleSessionKeepAlive(String transferId) {
    unawaited(_transferSessionService.keepAliveActiveSession(transferId));
  }

  void _scheduleCleanup(String uid, String transferId) {
    Future.delayed(TransferProgressService.defaultTerminalRetention, () {
      _db.ref('transfers/$uid/$transferId').remove();
    });
  }

  Future<void> _updateOwnRuntime(
    String transferId,
    Map<String, Object?> data,
  ) async {
    final uid = _resolvedAuthService.currentUser?.uid;
    if (uid == null) return;
    await _db.ref('transfers/$uid/$transferId').update(data);
  }

  Future<void> _updateRuntimeForSender(
    String senderUid,
    String transferId,
    Map<String, Object?> data,
  ) {
    return _db
        .ref('transfers/$senderUid/$transferId')
        .update(Map<String, Object?>.from(data));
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

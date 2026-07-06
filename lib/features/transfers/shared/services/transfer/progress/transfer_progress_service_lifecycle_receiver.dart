part of 'transfer_progress_service.dart';

extension TransferProgressServiceLifecycleReceiver on TransferProgressService {
  Future<void> markReceiverAccepted({
    required String senderUid,
    required String transferId,
  }) {
    _markTransferActive(transferId);
    return _updateRuntimeForSender(senderUid, transferId, {
      'receiverState': TransferRuntimeEndpointState.accepted,
      'stage': TransferRuntimeStage.accepted,
      'updatedAt': ServerValue.timestamp,
    });
  }

  Future<void> markReceiverReceiving({
    required String senderUid,
    required String transferId,
    double progress = 0.0,
  }) {
    _markTransferActive(transferId);
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    // Guard against per-chunk RTDB writes: only write when the throttle gate
    // allows it. Terminal (progress == 1.0) is always written.
    if (progress < 1.0 &&
        !_throttleGate.shouldWrite(transferId, progress, nowMs: nowMs)) {
      return Future.value();
    }
    _throttleGate.recordWrite(transferId, progress, nowMs: nowMs);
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

  Future<void> markReceiverCompleted({
    required String senderUid,
    required String transferId,
  }) {
    _markTransferInactive(transferId);
    return _markCompleted(senderUid: senderUid, transferId: transferId);
  }

  Future<void> markReceiverSkipped({
    required String senderUid,
    required String transferId,
    String? detail,
  }) {
    _markTransferInactive(transferId);
    return _markCompleted(
      senderUid: senderUid,
      transferId: transferId,
      completionReason: 'skipped',
      terminalDetail: detail,
    );
  }

  Future<void> markReceiverCancelled({
    required String senderUid,
    required String transferId,
    required String actor,
  }) {
    _markTransferInactive(transferId);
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

  Future<void> markReceiverFailed({
    required String senderUid,
    required String transferId,
    required String reason,
  }) {
    _markTransferInactive(transferId);
    return _markFailure(
      senderUid: senderUid,
      transferId: transferId,
      failureReason: reason,
      failedState: TransferRuntimeEndpointState.failed,
    );
  }
}

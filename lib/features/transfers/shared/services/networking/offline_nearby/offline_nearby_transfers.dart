part of 'offline_nearby_service.dart';

final Expando<Map<String, DateTime>> _offlineNearbyTransferStartedAt =
    Expando<Map<String, DateTime>>();

Map<String, DateTime> _offlineNearbyTransferStartTimesFor(
  OfflineNearbyService service,
) {
  return _offlineNearbyTransferStartedAt[service] ??= <String, DateTime>{};
}

Duration? _offlineNearbyEtaFor(
  OfflineNearbyService service,
  String transferId,
  double progress,
) {
  if (progress <= 0 || progress >= 1) {
    return progress >= 1 ? Duration.zero : null;
  }
  final startedAt = _offlineNearbyTransferStartTimesFor(service)[transferId];
  if (startedAt == null) return null;
  final elapsed = DateTime.now().difference(startedAt);
  if (elapsed.inMilliseconds <= 0) return null;
  final remainingMillis =
      (elapsed.inMilliseconds * ((1 / progress) - 1)).round();
  if (remainingMillis <= 0) return null;
  return Duration(milliseconds: remainingMillis);
}

extension OfflineNearbyTransfers on OfflineNearbyService {
  void _addTransfer(ActiveTransfer transfer) {
    final startedAt = _offlineNearbyTransferStartTimesFor(this);
    while (activeTransfers.length >= OfflineNearbyService._maxTransfers) {
      final oldest = activeTransfers.first;
      _transferCleanupTimers.remove(oldest.id)?.cancel();
      startedAt.remove(oldest.id);
      activeTransfers.removeAt(0);
    }
    startedAt.putIfAbsent(transfer.id, DateTime.now);
    activeTransfers.removeWhere((item) => item.id == transfer.id);
    activeTransfers.add(transfer);
  }

  void _updateTransfer(
    String transferId, {
    String? status,
    double? progress,
    String? detail,
    String? targetLabel,
    int? batchIndex,
    int? batchCount,
    Duration? etaRemaining,
    TransferUiPhase? phase,
  }) {
    final index = activeTransfers.indexWhere((item) => item.id == transferId);
    if (index == -1) return;
    if (progress != null) {
      _offlineNearbyTransferStartTimesFor(this)
          .putIfAbsent(transferId, DateTime.now);
    }
    final current = activeTransfers[index];
    activeTransfers[index] = current.copyWith(
      status: status,
      progress: progress,
      detail: detail,
      targetLabel: targetLabel,
      batchIndex: batchIndex,
      batchCount: batchCount,
      etaRemaining: etaRemaining ??
          (progress == null
              ? null
              : _offlineNearbyEtaFor(this, transferId, progress)),
      phase: phase,
    );
  }

  void _setTransferActions(
    String transferId, {
    String? primaryLabel,
    VoidCallback? primaryAction,
    String? secondaryLabel,
    VoidCallback? secondaryAction,
  }) {
    final index = activeTransfers.indexWhere((item) => item.id == transferId);
    if (index == -1) return;
    final current = activeTransfers[index];
    if (primaryLabel == null || primaryAction == null) {
      activeTransfers[index] = current.copyWith(clearActions: true);
      return;
    }
    activeTransfers[index] = current.copyWith(
      actionLabel: primaryLabel,
      action: primaryAction,
      secondaryActionLabel: secondaryLabel,
      secondaryAction: secondaryAction,
    );
  }

  void _scheduleTransferCleanup(String transferId) {
    _transferCleanupTimers.remove(transferId)?.cancel();
    _transferCleanupTimers[transferId] = Timer(
      const Duration(seconds: 30),
      () {
        activeTransfers.removeWhere((item) => item.id == transferId);
        _transferCleanupTimers.remove(transferId);
        _offlineNearbyTransferStartTimesFor(this).remove(transferId);
      },
    );
  }

  void _dismissTransfer(String transferId) {
    _transferCleanupTimers.remove(transferId)?.cancel();
    _offlineNearbyTransferStartTimesFor(this).remove(transferId);
    activeTransfers.removeWhere((item) => item.id == transferId);
  }
}

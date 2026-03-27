part of 'offline_nearby_service.dart';

extension OfflineNearbyTransfers on OfflineNearbyService {
  void _addTransfer(ActiveTransfer transfer) {
    while (activeTransfers.length >= OfflineNearbyService._maxTransfers) {
      final oldest = activeTransfers.first;
      _transferCleanupTimers.remove(oldest.id)?.cancel();
      activeTransfers.removeAt(0);
    }
    activeTransfers.removeWhere((item) => item.id == transfer.id);
    activeTransfers.add(transfer);
  }

  void _updateTransfer(
    String transferId, {
    String? status,
    double? progress,
    String? detail,
  }) {
    final index = activeTransfers.indexWhere((item) => item.id == transferId);
    if (index == -1) return;
    final current = activeTransfers[index];
    activeTransfers[index] = current.copyWith(
      status: status,
      progress: progress,
      detail: detail,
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
      },
    );
  }

  void _dismissTransfer(String transferId) {
    _transferCleanupTimers.remove(transferId)?.cancel();
    activeTransfers.removeWhere((item) => item.id == transferId);
  }
}

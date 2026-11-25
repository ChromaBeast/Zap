part of 'offline_nearby_service.dart';

final Expando<Map<String, DateTime>> _offlineNearbyTransferStartedAt =
    Expando<Map<String, DateTime>>();
final Expando<Map<String, int>> _offlineNearbyLastProgressUiAt =
    Expando<Map<String, int>>();

Map<String, DateTime> _offlineNearbyTransferStartTimesFor(
  OfflineNearbyService service,
) {
  return _offlineNearbyTransferStartedAt[service] ??= <String, DateTime>{};
}

Map<String, int> _offlineNearbyProgressUiTimesFor(
  OfflineNearbyService service,
) {
  return _offlineNearbyLastProgressUiAt[service] ??= <String, int>{};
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
  bool _isNearbyTransferCancelled(String transferId) {
    return _cancelledNearbyTransferIds.contains(transferId);
  }

  bool _markNearbyTransferCancelled(String transferId) {
    return _cancelledNearbyTransferIds.add(transferId);
  }

  void _forgetNearbyTransferState(String transferId) {
    unawaited(ForegroundServiceManager.stop(transferId: 'nearby:$transferId'));
    _cancelledNearbyTransferIds.remove(transferId);
    _loggedNearbyCancellationIds.remove(transferId);
    _offlineNearbyProgressUiTimesFor(this).remove(transferId);
  }

  void _addTransfer(ActiveTransfer transfer) {
    _syncBackgroundLease(transfer);
    final startedAt = _offlineNearbyTransferStartTimesFor(this);
    while (activeTransfers.length >= OfflineNearbyService._maxTransfers) {
      final oldest = activeTransfers.first;
      _transferCleanupTimers.remove(oldest.id)?.cancel();
      startedAt.remove(oldest.id);
      _forgetNearbyTransferState(oldest.id);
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
    int? transferredBytes,
    int? totalBytes,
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
    // Nearby transfers report each 1 MB chunk. Limit identical-status progress
    // writes to the reactive list to 10/sec; terminal and status changes pass.
    final progressOnlyUpdate = progress != null &&
        progress < 1.0 &&
        (status == null || status == current.status) &&
        detail == null &&
        targetLabel == null &&
        batchIndex == null &&
        batchCount == null &&
        etaRemaining == null &&
        phase == null;
    if (progressOnlyUpdate) {
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final lastUpdateMs = _offlineNearbyProgressUiTimesFor(this)[transferId];
      if (lastUpdateMs != null && nowMs - lastUpdateMs < 100) return;
      _offlineNearbyProgressUiTimesFor(this)[transferId] = nowMs;
    }
    activeTransfers[index] = current.copyWith(
      status: status,
      progress: progress,
      detail: detail,
      targetLabel: targetLabel,
      batchIndex: batchIndex,
      batchCount: batchCount,
      transferredBytes: transferredBytes,
      totalBytes: totalBytes,
      etaRemaining: etaRemaining ??
          (progress == null
              ? null
              : _offlineNearbyEtaFor(this, transferId, progress)),
      phase: phase,
    );
    _syncBackgroundLease(activeTransfers[index]);
  }

  void _syncBackgroundLease(ActiveTransfer transfer) {
    final lease = 'nearby:${transfer.id}';
    if (transfer.phase.isTerminal ||
        transfer.phase == TransferUiPhase.waiting) {
      unawaited(ForegroundServiceManager.stop(transferId: lease));
    } else {
      unawaited(ForegroundServiceManager.start(
          transferId: lease,
          onInterrupted: (_) => unawaited(cancelTransfer(transfer.id))));
    }
  }

  void _setTransferActions(
    String transferId, {
    String? primaryLabel,
    VoidCallback? primaryAction,
    String? secondaryLabel,
    VoidCallback? secondaryAction,
    TransferActionKind? primaryKind,
    TransferActionKind? secondaryKind,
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
      actionKind: primaryKind,
      secondaryActionKind: secondaryKind,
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
        _forgetNearbyTransferState(transferId);
      },
    );
  }

  void _dismissTransfer(String transferId) {
    _transferCleanupTimers.remove(transferId)?.cancel();
    _offlineNearbyTransferStartTimesFor(this).remove(transferId);
    _forgetNearbyTransferState(transferId);
    activeTransfers.removeWhere((item) => item.id == transferId);
  }

  void _clearNearbyTransferActions(String transferId) {
    final index = activeTransfers.indexWhere((item) => item.id == transferId);
    if (index == -1) return;
    activeTransfers[index] =
        activeTransfers[index].copyWith(clearActions: true);
  }

  Future<void> _logNearbyCancellationOnce({
    required String transferId,
    required String fileName,
    required int fileSize,
    required String userOrDeviceName,
    required bool isSender,
    String? filePath,
  }) async {
    if (!_loggedNearbyCancellationIds.add(transferId)) return;
    await _logHistory(
      historyId: transferId,
      transferId: transferId,
      fileName: fileName,
      fileSize: fileSize,
      userOrDeviceName: userOrDeviceName,
      isSender: isSender,
      status: 'cancelled',
      filePath: filePath,
    );
  }
}

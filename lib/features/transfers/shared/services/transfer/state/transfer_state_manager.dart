import 'dart:async';

import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/state/app_runtime.dart';

/// Source of a transfer (which transport service initiated it).
enum TransferSource {
  nearbyNative,
  nearbyCompat,
  lanSocket,
  webrtc,
  unknown,
}

/// A unified manager for all transfer state across transport services.
/// 
/// Instead of each transport service maintaining its own list of transfers,
/// they all report to this central manager, providing:
/// - A single source of truth for UI
/// - Global transfer queue management
/// - Unified progress tracking
/// - Cross-service transfer history
class TransferStateManager extends AppResource {
  TransferStateManager();

  /// All active transfers across all transport services.
  final activeTransfers = <ActiveTransfer>[].signal;

  /// Map of transfer ID to source service.
  final Map<String, TransferSource> _transferSources = {};

  /// Map of transfer ID to cancellation callback.
  final Map<String, Future<void> Function()> _cancelCallbacks = {};

  /// Map of transfer ID to auto-dismiss timers.
  final Map<String, Timer> _dismissTimers = {};

  /// Stream controller for transfer events.
  final _eventsController = StreamController<TransferEvent>.broadcast();

  /// Stream of transfer events (added, updated, removed).
  Stream<TransferEvent> get events => _eventsController.stream;

  /// Adds a new transfer to the manager.
  void addTransfer(
    ActiveTransfer transfer, {
    required TransferSource source,
    Future<void> Function()? onCancel,
  }) {
    // Remove any existing transfer with same ID
    final existingIndex = activeTransfers.indexWhere((t) => t.id == transfer.id);
    if (existingIndex >= 0) {
      activeTransfers.removeAt(existingIndex);
    }

    activeTransfers.add(transfer);
    _transferSources[transfer.id] = source;
    if (onCancel != null) {
      _cancelCallbacks[transfer.id] = onCancel;
    }

    _eventsController.add(TransferEvent(
      type: TransferEventType.added,
      transferId: transfer.id,
      transfer: transfer,
    ));
  }

  /// Updates an existing transfer.
  void updateTransfer(String transferId, {
    String? status,
    double? progress,
    String? detail,
    TransferUiPhase? phase,
    Duration? etaRemaining,
  }) {
    final index = activeTransfers.indexWhere((t) => t.id == transferId);
    if (index < 0) return;

    final current = activeTransfers[index];
    final updated = current.copyWith(
      status: status,
      progress: progress,
      detail: detail,
      phase: phase,
      etaRemaining: etaRemaining,
    );

    activeTransfers[index] = updated;

    if (phase == TransferUiPhase.completed) {
      _dismissTimers[transferId]?.cancel();
      _dismissTimers[transferId] = Timer(const Duration(seconds: 3), () {
        removeTransfer(transferId);
      });
    } else if (phase == TransferUiPhase.failed ||
        phase == TransferUiPhase.cancelled) {
      // C4 fix: arm a dismiss timer for terminal failure phases too, so
      // failed/cancelled transfers don't accumulate in activeTransfers forever.
      _dismissTimers[transferId]?.cancel();
      _dismissTimers[transferId] = Timer(const Duration(seconds: 6), () {
        removeTransfer(transferId);
      });
    } else if (phase != null) {
      _dismissTimers.remove(transferId)?.cancel();
    }

    _eventsController.add(TransferEvent(
      type: TransferEventType.updated,
      transferId: transferId,
      transfer: updated,
    ));
  }

  /// Removes a transfer from the manager.
  void removeTransfer(String transferId) {
    _dismissTimers.remove(transferId)?.cancel();
    final index = activeTransfers.indexWhere((t) => t.id == transferId);
    if (index < 0) return;

    final transfer = activeTransfers[index];
    activeTransfers.removeAt(index);
    _transferSources.remove(transferId);
    _cancelCallbacks.remove(transferId);

    _eventsController.add(TransferEvent(
      type: TransferEventType.removed,
      transferId: transferId,
      transfer: transfer,
    ));
  }

  /// Cancels a transfer.
  Future<void> cancelTransfer(String transferId) async {
    final cancelCallback = _cancelCallbacks[transferId];
    if (cancelCallback != null) {
      await cancelCallback();
    }
    updateTransfer(
      transferId,
      status: 'Cancelled',
      phase: TransferUiPhase.cancelled,
    );
  }

  /// Gets a transfer by ID.
  ActiveTransfer? getTransfer(String transferId) {
    final index = activeTransfers.indexWhere((t) => t.id == transferId);
    return index >= 0 ? activeTransfers[index] : null;
  }

  /// Gets the source of a transfer.
  TransferSource? getTransferSource(String transferId) {
    return _transferSources[transferId];
  }

  /// Gets all transfers from a specific source.
  List<ActiveTransfer> getTransfersBySource(TransferSource source) {
    return activeTransfers
        .where((t) => _transferSources[t.id] == source)
        .toList(growable: false);
  }

  /// Gets all active (non-terminal) transfers.
  List<ActiveTransfer> get activeTransfersOnly {
    return activeTransfers
        .where((t) => t.phase != TransferUiPhase.completed &&
                     t.phase != TransferUiPhase.failed &&
                     t.phase != TransferUiPhase.cancelled)
        .toList(growable: false);
  }

  /// Gets all completed transfers.
  List<ActiveTransfer> get completedTransfers {
    return activeTransfers
        .where((t) => t.phase == TransferUiPhase.completed)
        .toList(growable: false);
  }

  /// Gets all failed transfers.
  List<ActiveTransfer> get failedTransfers {
    return activeTransfers
        .where((t) => t.phase == TransferUiPhase.failed)
        .toList(growable: false);
  }

  /// Clears all terminal transfers (completed, failed, cancelled).
  void clearTerminalTransfers() {
    // 2.5 fix: emit removed events so listeners are correctly notified.
    final toRemove = activeTransfers
        .where((t) =>
            t.phase == TransferUiPhase.completed ||
            t.phase == TransferUiPhase.failed ||
            t.phase == TransferUiPhase.cancelled)
        .toList(growable: false);
    for (final t in toRemove) {
      _dismissTimers.remove(t.id)?.cancel();
      _transferSources.remove(t.id);
      _cancelCallbacks.remove(t.id);
    }
    activeTransfers.removeWhere((t) =>
        t.phase == TransferUiPhase.completed ||
        t.phase == TransferUiPhase.failed ||
        t.phase == TransferUiPhase.cancelled);
    for (final t in toRemove) {
      _eventsController.add(TransferEvent(
        type: TransferEventType.removed,
        transferId: t.id,
        transfer: t,
      ));
    }
  }

  /// Clears all transfers.
  void clearAll() {
    // 2.5 fix: emit removed events for each transfer before clearing.
    final snapshot = activeTransfers.toList(growable: false);
    for (final timer in _dismissTimers.values) {
      timer.cancel();
    }
    _dismissTimers.clear();
    activeTransfers.clear();
    _transferSources.clear();
    _cancelCallbacks.clear();
    for (final t in snapshot) {
      _eventsController.add(TransferEvent(
        type: TransferEventType.removed,
        transferId: t.id,
        transfer: t,
      ));
    }
  }

  @override
  void onClose() {
    // Cancel all pending dismiss timers before closing the events stream
    // to avoid timer callbacks firing on a disposed object.
    for (final timer in _dismissTimers.values) {
      timer.cancel();
    }
    _dismissTimers.clear();
    _eventsController.close();
    super.onClose();
  }
}

/// Event types for transfer state changes.
enum TransferEventType {
  added,
  updated,
  removed,
}

/// A transfer state change event.
class TransferEvent {
  const TransferEvent({
    required this.type,
    required this.transferId,
    this.transfer,
  });

  final TransferEventType type;
  final String transferId;
  final ActiveTransfer? transfer;
}

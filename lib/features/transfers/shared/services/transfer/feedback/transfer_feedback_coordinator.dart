import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:zap/features/transfers/shared/services/transfer/feedback/transfer_feedback_service.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';

/// One transport's live transfer rows plus the signal that changes with them.
class TransferFeedbackSource {
  const TransferFeedbackSource({required this.listenable, required this.read});

  final Listenable listenable;
  final List<ActiveTransfer> Function() read;
}

/// Returns a source once its transport is registered, otherwise null.
typedef TransferFeedbackSourceResolver = TransferFeedbackSource? Function();

/// Fires transfer haptics/sounds from the transports' live rows, so feedback
/// does not depend on a transfer card being on screen.
///
/// Diffs each transfer's phase by id: a new running row is "started", the
/// first entry into transferring is "connection established", and a
/// running-to-terminal transition reports the outcome exactly once.
class TransferFeedbackCoordinator extends AppResource {
  TransferFeedbackCoordinator({
    required List<TransferFeedbackSourceResolver> sources,
    required TransferFeedbackService? Function() feedback,
  })  : _slots = [for (final resolve in sources) _SourceSlot(resolve)],
        _feedback = feedback;

  /// Ids remembered after their rows disappear, so a row that is removed and
  /// re-added (or cleaned up then recreated) does not replay feedback.
  static const int maxTrackedTransfers = 500;

  final List<_SourceSlot> _slots;
  final TransferFeedbackService? Function() _feedback;
  final LinkedHashMap<String, _TrackedTransfer> _tracked =
      LinkedHashMap<String, _TrackedTransfer>();
  bool _closed = false;

  static final Set<TransferFeedbackCoordinator> _live = {};

  /// Lets a transport that registers after the session started be observed
  /// by every live coordinator (normally one per signed-in session).
  static void bindRegisteredSources() {
    for (final coordinator in List.of(_live)) {
      coordinator.bindSources();
    }
  }

  /// Whether every source has been found and is being observed.
  bool get allSourcesBound => _slots.every((slot) => slot.source != null);

  @override
  void onInit() {
    super.onInit();
    _live.add(this);
    // Registration modules register the transports in the same synchronous
    // pass that creates this; bind once they have all been put.
    scheduleMicrotask(bindSources);
  }

  /// Binds sources registered since the last call and rebinds any whose
  /// transport instance was replaced. Safe to call repeatedly; transports
  /// that register late call it once they exist.
  void bindSources() {
    if (_closed) return;
    var changed = false;
    for (final slot in _slots) {
      final next = slot.resolve();
      if (identical(next?.listenable, slot.source?.listenable)) continue;
      slot.detach(_onSourceChanged);
      slot.source = next;
      next?.listenable.addListener(_onSourceChanged);
      changed = true;
    }
    if (changed) _onSourceChanged();
  }

  void _onSourceChanged() {
    if (_closed) return;
    final feedback = _feedback();
    for (final slot in _slots) {
      final source = slot.source;
      if (source == null) continue;
      for (final transfer in source.read()) {
        _diff(transfer, feedback);
      }
    }
  }

  void _diff(ActiveTransfer transfer, TransferFeedbackService? feedback) {
    final terminal = transfer.phase.isTerminal ||
        TransferStringUtils.isTerminalStatus(transfer.status);
    final tracked = _tracked[transfer.id];
    if (tracked == null) {
      final next = _TrackedTransfer(transfer.progress)
        // A row first seen already finished (restored, or observed late)
        // has no audible outcome to report.
        ..outcomeReported = terminal;
      _remember(transfer.id, next);
      if (terminal) return;
      feedback?.onTransferStarted();
      _onRunningUpdate(next, transfer, feedback);
      return;
    }

    if (terminal) {
      if (!tracked.outcomeReported) {
        tracked.outcomeReported = true;
        _reportOutcome(transfer, feedback);
      }
    } else {
      if (tracked.outcomeReported) {
        // Retried under the same id: report the new attempt's outcome.
        tracked
          ..outcomeReported = false
          ..connected = false;
      }
      _onRunningUpdate(tracked, transfer, feedback);
    }
    tracked.progress = transfer.progress;
  }

  void _onRunningUpdate(
    _TrackedTransfer tracked,
    ActiveTransfer transfer,
    TransferFeedbackService? feedback,
  ) {
    if (!tracked.connected && transfer.phase == TransferUiPhase.transferring) {
      tracked.connected = true;
      feedback?.onConnectionEstablished();
    }
    if (tracked.progress < 0.5 && transfer.progress >= 0.5) {
      feedback?.onTransferProgress();
    }
  }

  void _reportOutcome(ActiveTransfer transfer, TransferFeedbackService? fb) {
    switch (transfer.phase) {
      case TransferUiPhase.completed:
        final count = transfer.batchCount ?? 1;
        if (count > 1) {
          fb?.onBatchCompleted(count);
        } else if (transfer.isDownload) {
          fb?.onFileReceived();
        } else {
          fb?.onTransferCompleted();
        }
      case TransferUiPhase.failed:
        fb?.onTransferFailed();
      case TransferUiPhase.cancelled:
        fb?.onTransferCancelled();
      case TransferUiPhase.preparing:
      case TransferUiPhase.waiting:
      case TransferUiPhase.transferring:
      case TransferUiPhase.verifying:
        break;
    }
  }

  void _remember(String id, _TrackedTransfer tracked) {
    while (_tracked.length >= maxTrackedTransfers) {
      _tracked.remove(_tracked.keys.first);
    }
    _tracked[id] = tracked;
  }

  @override
  void onClose() {
    _closed = true;
    _live.remove(this);
    for (final slot in _slots) {
      slot.detach(_onSourceChanged);
    }
    _tracked.clear();
    super.onClose();
  }
}

class _SourceSlot {
  _SourceSlot(this.resolve);

  final TransferFeedbackSourceResolver resolve;
  TransferFeedbackSource? source;

  void detach(VoidCallback listener) {
    final current = source;
    source = null;
    if (current == null) return;
    try {
      current.listenable.removeListener(listener);
    } catch (error) {
      // A disposed transport holds no listeners, so there is nothing to undo.
      Zap.log('TransferFeedbackCoordinator: source already disposed ($error)');
    }
  }
}

class _TrackedTransfer {
  _TrackedTransfer(this.progress);

  double progress;
  bool connected = false;
  bool outcomeReported = false;
}

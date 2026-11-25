part of '../local_share_workflow.dart';

mixin _LocalShareStateMixin on AppFeatureState {
  abstract final WebRTCManager _webRTCManager;
  abstract final AuthService _authService;
  abstract final DeviceService _deviceService;
  abstract final TransferSessionService _sessionService;

  final _transfers = <String, ActiveTransfer>{}.signal;
  List<ActiveTransfer> get transfers => _transfers.values.toList();
  final Map<String, String> _transferSessionIds = {};

  final Map<String, DateTime> _lastNudgeTimes = {};
  final Map<String, DateTime> _transferStartedAt = {};
  static const int _nudgeDebounceSeconds = 30;

  Duration? _etaRemainingForProgress(String transferId, double progress) {
    final startedAt = _transferStartedAt[transferId];
    if (startedAt == null || progress <= 0 || progress >= 1) return null;
    final elapsed = DateTime.now().difference(startedAt);
    if (elapsed.inMilliseconds <= 0) return null;
    final remainingMillis =
        (elapsed.inMilliseconds * ((1 / progress) - 1)).round();
    if (remainingMillis <= 0) return null;
    return Duration(milliseconds: remainingMillis);
  }

  void _addTransfer(
    String id,
    String fileName, {
    required bool isDownload,
    String? targetLabel,
    int? batchIndex,
    int? batchCount,
    Duration? etaRemaining,
    TransferUiPhase? phase,
  }) {
    if (_transfers.length >= 10) {
      _transfers.remove(_transfers.keys.first);
    }
    _transferStartedAt[id] = DateTime.now();
    _transfers[id] = ActiveTransfer(
      id: id,
      fileName: fileName,
      status: 'Connecting…',
      progress: 0.0,
      isDownload: isDownload,
      targetLabel: targetLabel,
      batchIndex: batchIndex,
      batchCount: batchCount,
      etaRemaining: etaRemaining,
      phase: phase ?? (isDownload ? TransferUiPhase.waiting : TransferUiPhase.preparing),
    );
    unawaited(ForegroundServiceManager.start());
  }

  void _update(
    String id, {
    String? status,
    double? progress,
    String? detail,
    String? targetLabel,
    int? batchIndex,
    int? batchCount,
    Duration? etaRemaining,
    TransferUiPhase? phase,
  }) {
    final t = _transfers[id];
    if (t == null) return;
    _transfers[id] = t.copyWith(
      status: status,
      progress: progress,
      detail: detail,
      targetLabel: targetLabel,
      batchIndex: batchIndex,
      batchCount: batchCount,
      etaRemaining: etaRemaining,
      phase: phase,
    );
  }

  void _scheduleCleanup(String id) {
    Future.delayed(const Duration(seconds: 30), () {
      _transferSessionIds.remove(id);
      _transferStartedAt.remove(id);
      _transfers.remove(id);
    });
  }

  void _setLiveCancelAction(String transferId);

  void _setActions(
    String id, {
    String? primaryLabel,
    VoidCallback? primaryAction,
    String? secondaryLabel,
    VoidCallback? secondaryAction,
    TransferActionKind? primaryKind,
    TransferActionKind? secondaryKind,
  }) {
    final transfer = _transfers[id];
    if (transfer == null) return;
    final hasPrimary = primaryLabel != null && primaryAction != null;
    final hasSecondary = secondaryLabel != null && secondaryAction != null;
    if (!hasPrimary && !hasSecondary) {
      _transfers[id] = transfer.copyWith(clearActions: true);
      return;
    }
    _transfers[id] = transfer
        .copyWith(clearActions: true)
        .copyWith(
          actionLabel: primaryLabel,
          action: primaryAction,
          secondaryActionLabel: secondaryLabel,
          secondaryAction: secondaryAction,
          actionKind: primaryKind,
          secondaryActionKind: secondaryKind,
        );
  }

  String? _activeTransferId() {
    for (final entry in _transfers.entries) {
      if (!TransferStringUtils.isTerminalStatus(entry.value.status)) {
        return entry.key;
      }
    }
    return null;
  }
}

part of 'transfer_progress_item.dart';

String _buildTransferTrustLabel(ActiveTransfer transfer) {
  if (transfer.phase == TransferUiPhase.verifying) {
    return 'Verifying checksum';
  }
  if (transfer.phase == TransferUiPhase.completed) {
    return 'Transfer verified';
  }
  if (transfer.progress >= 1.0 && transfer.phase.isTerminal) return 'Delivered';
  return 'Encrypted';
}

String _formatTransferEta(Duration etaRemaining) {
  final totalSeconds = etaRemaining.inSeconds;
  if (totalSeconds <= 0) return 'Almost done';
  final minutes = etaRemaining.inMinutes;
  final seconds = etaRemaining.inSeconds % 60;
  if (minutes > 0) {
    return 'ETA ${minutes}m ${seconds}s';
  }
  return 'ETA ${seconds}s';
}

String? _buildEtaConfidenceLabel(ActiveTransfer transfer) {
  if (transfer.phase.isTerminal || transfer.etaRemaining == null) {
    _EtaConfidenceTracker.clear(transfer.id);
    return null;
  }
  final scoreTransfer = _EtaConfidenceTracker.scoreTransfer;
  final score = scoreTransfer(transfer);
  if (transfer.phase == TransferUiPhase.verifying || score >= 0.72) {
    return 'High';
  }
  if (score >= 0.45) {
    return 'Medium';
  }
  return 'Low';
}

class _EtaConfidenceTracker {
  static const int _window = 6;
  static final Map<String, _EtaSampleWindow> _windows =
      <String, _EtaSampleWindow>{};

  static void clear(String transferId) {
    _windows.remove(transferId);
  }

  static double scoreTransfer(ActiveTransfer transfer) {
    final eta = transfer.etaRemaining;
    if (eta == null) return transfer.progress;
    _pruneStale();
    final sample = eta.inSeconds.clamp(0, 24 * 60 * 60);
    final window =
        _windows.putIfAbsent(transfer.id, () => _EtaSampleWindow(<int>[]));
    window.lastObservedAt = DateTime.now();
    window.push(sample, maxSize: _window);

    final values = window.values;
    if (values.length < 3) {
      return _fallbackScore(transfer.progress);
    }

    final diffs = <int>[];
    var increases = 0;
    for (var i = 1; i < values.length; i++) {
      final delta = values[i] - values[i - 1];
      diffs.add(delta.abs());
      if (delta > 2) {
        increases++;
      }
    }

    final meanEta = values.reduce((a, b) => a + b) / values.length;
    final meanDiff = diffs.reduce((a, b) => a + b) / diffs.length;
    final volatility = meanDiff / math.max(1.0, meanEta);
    final increaseRatio = increases / math.max(1, diffs.length);

    final stabilityPenalty =
        (volatility * 2.0 + increaseRatio * 0.5).clamp(0.0, 1.0);
    final progressBoost = (transfer.progress * 0.25).clamp(0.0, 0.25);
    final score = (1.0 - stabilityPenalty + progressBoost).clamp(0.0, 1.0);
    return score;
  }

  static double _fallbackScore(double progress) {
    if (progress >= 0.8) return 0.78;
    if (progress >= 0.35) return 0.52;
    return 0.28;
  }

  static void _pruneStale() {
    if (_windows.isEmpty) return;
    final cutoff = DateTime.now().subtract(const Duration(minutes: 5));
    _windows.removeWhere((_, value) => value.lastObservedAt.isBefore(cutoff));
  }
}

class _EtaSampleWindow {
  _EtaSampleWindow(this.values);

  final List<int> values;
  DateTime lastObservedAt = DateTime.now();

  void push(int value, {required int maxSize}) {
    final hasPrior = values.isNotEmpty;
    if (hasPrior && values.last == value) {
      return;
    }
    values.add(value);
    if (values.length > maxSize) {
      values.removeAt(0);
    }
  }
}

({
  String? primaryLabel,
  VoidCallback? primaryAction,
  String? secondaryLabel,
  VoidCallback? secondaryAction,
}) _deriveFallbackRecoveryAction(ActiveTransfer transfer) {
  final raw = '${transfer.status} ${transfer.detail ?? ''}'.toLowerCase();
  final hasPermissionIssue = raw.contains('permission');
  final hasTimeoutIssue = raw.contains('timeout') || raw.contains('timed out');
  final hasChecksumIssue = raw.contains('checksum') || raw.contains('verify');
  final needsRecovery = transfer.phase == TransferUiPhase.failed ||
      transfer.phase == TransferUiPhase.cancelled;
  if (!needsRecovery) {
    return (
      primaryLabel: null,
      primaryAction: null,
      secondaryLabel: null,
      secondaryAction: null,
    );
  }

  if (hasPermissionIssue) {
    return (
      primaryLabel: 'Open Settings',
      primaryAction: () {
        if (Zap.isRegistered<PermissionService>()) {
          Zap.find<PermissionService>().openSystemSettings();
        }
      },
      secondaryLabel: 'Setup Checklist',
      secondaryAction: () => Zap.toNamed(AppRoutes.setupChecklist),
    );
  }
  if (hasTimeoutIssue) {
    return (
      primaryLabel: 'Setup Checklist',
      primaryAction: () => Zap.toNamed(AppRoutes.setupChecklist),
      secondaryLabel: 'View History',
      secondaryAction: () => Zap.toNamed(AppRoutes.history),
    );
  }
  if (hasChecksumIssue) {
    return (
      primaryLabel: 'View Receipt',
      primaryAction: () => Zap.toNamed(AppRoutes.history),
      secondaryLabel: 'Setup Checklist',
      secondaryAction: () => Zap.toNamed(AppRoutes.setupChecklist),
    );
  }
  return (
    primaryLabel: 'View History',
    primaryAction: () => Zap.toNamed(AppRoutes.history),
    secondaryLabel: 'Setup Checklist',
    secondaryAction: () => Zap.toNamed(AppRoutes.setupChecklist),
  );
}

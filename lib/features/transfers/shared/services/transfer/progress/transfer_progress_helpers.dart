import 'dart:async';
import 'dart:collection';

import 'package:zap/l10n/app_copy.dart';

/// What an ETA readout can honestly say.
enum TransferEtaState {
  /// Too few samples to know the speed yet.
  calculating,

  /// A smoothed speed exists; the ETA is meaningful.
  estimating,

  /// No bytes arrived for longer than the stall threshold.
  stalled,
}

class TransferProgressSnapshot {
  const TransferProgressSnapshot({
    required this.currentSpeedBps,
    required this.averageSpeedBps,
    required this.estimatedSecondsRemaining,
    required this.percentComplete,
    required this.transferredBytes,
    required this.totalBytes,
    this.rttMs,
    this.smoothedSpeedBps = 0,
    this.etaState = TransferEtaState.calculating,
  });

  /// Exponentially smoothed speed; the ETA is computed from it.
  final int smoothedSpeedBps;
  final TransferEtaState etaState;

  final int currentSpeedBps;
  final int averageSpeedBps;
  final int estimatedSecondsRemaining;
  final double percentComplete;
  final int transferredBytes;
  final int totalBytes;
  final int? rttMs;

  Map<String, dynamic> toJson() {
    return {
      'currentSpeedBps': currentSpeedBps,
      'averageSpeedBps': averageSpeedBps,
      'estimatedSecondsRemaining': estimatedSecondsRemaining,
      'percentComplete': percentComplete,
      'transferredBytes': transferredBytes,
      'totalBytes': totalBytes,
      if (rttMs != null) 'rttMs': rttMs,
    };
  }
}

class TransferProgressWindowSampler {
  TransferProgressWindowSampler({
    this.currentWindow = const Duration(milliseconds: 250),
    this.averageWindow = const Duration(seconds: 5),
    this.stallThreshold = const Duration(seconds: 5),
    this.smoothing = 0.3,
  });

  /// No byte progress for this long (before completion) counts as stalled.
  final Duration stallThreshold;

  /// EMA weight of the newest speed reading, in (0, 1].
  final double smoothing;
  double _emaBps = 0;
  int? _lastBytes;
  int _lastAdvanceMs = 0;

  final Duration currentWindow;
  final Duration averageWindow;
  final Queue<_TransferProgressSample> _samples =
      Queue<_TransferProgressSample>();

  TransferProgressSnapshot record({
    required int transferredBytes,
    required int totalBytes,
    int? nowMs,
    int? rttMs,
  }) {
    final timestampMs = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final normalizedTransferred = transferredBytes < 0 ? 0 : transferredBytes;
    final normalizedTotal = totalBytes < 0 ? 0 : totalBytes;
    _samples.addLast(_TransferProgressSample(
      timestampMs: timestampMs,
      transferredBytes: normalizedTransferred,
    ));
    _prune(timestampMs);
    if (_lastBytes == null || normalizedTransferred != _lastBytes) {
      _lastAdvanceMs = timestampMs;
    }
    _lastBytes = normalizedTransferred;
    final stalled = normalizedTransferred < normalizedTotal &&
        timestampMs - _lastAdvanceMs > stallThreshold.inMilliseconds;

    final currentSpeed = _speedForWindow(currentWindow, timestampMs);
    final averageSpeed = _speedForWindow(averageWindow, timestampMs);
    final instantSpeed = currentSpeed > 0 ? currentSpeed : averageSpeed;
    if (stalled) {
      _emaBps = 0;
    } else if (instantSpeed > 0) {
      _emaBps = _emaBps <= 0
          ? instantSpeed.toDouble()
          : smoothing * instantSpeed + (1 - smoothing) * _emaBps;
    }
    final effectiveSpeed = _emaBps.round();
    final remainingBytes =
        (normalizedTotal - normalizedTransferred).clamp(0, 1 << 62);
    final etaSeconds = effectiveSpeed <= 0
        ? 0
        : (remainingBytes / effectiveSpeed).ceil().clamp(0, 1 << 31).toInt();
    final percent = normalizedTotal <= 0
        ? 0.0
        : (normalizedTransferred / normalizedTotal * 100).clamp(0.0, 100.0);

    return TransferProgressSnapshot(
      currentSpeedBps: currentSpeed,
      averageSpeedBps: averageSpeed,
      estimatedSecondsRemaining: etaSeconds,
      percentComplete: percent,
      transferredBytes: normalizedTransferred,
      totalBytes: normalizedTotal,
      rttMs: rttMs,
      smoothedSpeedBps: effectiveSpeed,
      etaState: stalled
          ? TransferEtaState.stalled
          : effectiveSpeed > 0
              ? TransferEtaState.estimating
              : TransferEtaState.calculating,
    );
  }

  void reset() {
    _samples.clear();
    _emaBps = 0;
    _lastBytes = null;
    _lastAdvanceMs = 0;
  }

  void _prune(int nowMs) {
    final cutoff = nowMs - averageWindow.inMilliseconds;
    while (_samples.length > 2 && _samples.first.timestampMs < cutoff) {
      _samples.removeFirst();
    }
  }

  int _speedForWindow(Duration window, int nowMs) {
    if (_samples.length < 2) return 0;
    final cutoff = nowMs - window.inMilliseconds;
    var base = _samples.lastWhere(
      (s) => s.timestampMs < cutoff,
      orElse: () => _samples.first,
    );
    final latest = _samples.last;
    // If no sample older than the cutoff was found, fall back to the
    // second-to-last element. Avoid toList() by walking the iterator.
    if (identical(base, latest)) {
      _TransferProgressSample? prev;
      for (final s in _samples) {
        if (!identical(s, latest)) prev = s;
      }
      if (prev == null) return 0;
      base = prev;
    }
    final elapsedMs = latest.timestampMs - base.timestampMs;
    if (elapsedMs <= 0) return 0;
    final deltaBytes = latest.transferredBytes - base.transferredBytes;
    if (deltaBytes <= 0) return 0;
    return (deltaBytes * 1000 / elapsedMs).round();
  }
}

class _TransferProgressSample {
  const _TransferProgressSample({
    required this.timestampMs,
    required this.transferredBytes,
  });

  final int timestampMs;
  final int transferredBytes;
}

class TransferProgressFormatting {
  const TransferProgressFormatting._();

  static String speed(int bytesPerSecond) {
    final abs = bytesPerSecond.abs();
    if (abs >= 1024 * 1024 * 1024) {
      return '${(bytesPerSecond / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB/s';
    }
    if (abs >= 1024 * 1024) {
      final mbps = bytesPerSecond / (1024 * 1024);
      return '${mbps >= 100 ? mbps.toStringAsFixed(0) : mbps.toStringAsFixed(1)} MB/s';
    }
    if (abs >= 1024) {
      return '${(bytesPerSecond / 1024).toStringAsFixed(0)} KB/s';
    }
    return '$bytesPerSecond B/s';
  }

  /// "Calculating…" before a speed is known, "Stalled" when bytes stopped,
  /// otherwise [eta]. Never prints "ETA 0 s".
  static String etaFor(TransferProgressSnapshot snapshot) {
    switch (snapshot.etaState) {
      case TransferEtaState.calculating:
        return AppCopy.text('uiCalculating');
      case TransferEtaState.stalled:
        return AppCopy.text('uiStalled');
      case TransferEtaState.estimating:
        return eta(snapshot.estimatedSecondsRemaining);
    }
  }

  static String eta(int seconds) {
    if (seconds <= 0) return 'ETA --';
    if (seconds < 60) return 'ETA $seconds s';
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    if (minutes < 60) {
      return remainingSeconds == 0
          ? 'ETA $minutes m'
          : 'ETA $minutes m $remainingSeconds s';
    }
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return remainingMinutes == 0
        ? 'ETA $hours h'
        : 'ETA $hours h $remainingMinutes m';
  }
}

/// Throttles progress updates to Firebase RTDB to reduce write frequency.
/// Uses separate thresholds for progress delta and time elapsed.
class TransferProgressThrottleGate {
  /// Minimum progress change (1%) to trigger a write
  static const double _writeThreshold = 0.01;

  /// Minimum time between RTDB writes (1500ms for cost optimization)
  static const int _minTimeBetweenWritesMs = 1500;

  /// For UI updates, use a much shorter interval
  static const int _minTimeBetweenUiUpdatesMs = 100;

  final Map<String, _TransferProgressWriteState> _states = {};

  void reset(String transferId) {
    _states[transferId] = _TransferProgressWriteState();
  }

  /// Returns true if enough progress or time has elapsed to warrant a RTDB write.
  bool shouldWrite(
    String transferId,
    double progress, {
    required int nowMs,
  }) {
    final state = _states.putIfAbsent(
      transferId,
      _TransferProgressWriteState.new,
    );

    // Always write on completion
    if (progress >= 1.0) {
      return true;
    }

    final progressDiff = progress - state.lastWrittenProgress;
    final timeSinceLastWrite = nowMs - state.lastWriteTimeMs;
    return progressDiff >= _writeThreshold &&
        timeSinceLastWrite >= _minTimeBetweenWritesMs;
  }

  /// Returns true if enough time has elapsed for a UI update.
  /// This is separate from RTDB writes to allow smooth UI animation.
  bool shouldUpdateUi(
    String transferId,
    double progress, {
    required int nowMs,
  }) {
    final state = _states.putIfAbsent(
      transferId,
      _TransferProgressWriteState.new,
    );

    // Always update on completion
    if (progress >= 1.0) {
      return true;
    }

    final timeSinceLastUiUpdate = nowMs - state.lastUiUpdateTimeMs;
    return timeSinceLastUiUpdate >= _minTimeBetweenUiUpdatesMs;
  }

  void recordWrite(
    String transferId,
    double progress, {
    required int nowMs,
  }) {
    final state = _states.putIfAbsent(
      transferId,
      _TransferProgressWriteState.new,
    );
    state.lastWrittenProgress = progress;
    state.lastWriteTimeMs = nowMs;
    state.lastUiUpdateTimeMs = nowMs;
  }

  void recordUiUpdate(
    String transferId, {
    required int nowMs,
  }) {
    final state = _states.putIfAbsent(
      transferId,
      _TransferProgressWriteState.new,
    );
    state.lastUiUpdateTimeMs = nowMs;
  }

  void clear(String transferId) {
    _states.remove(transferId);
  }
}

class TransferProgressWatchSession {
  TransferProgressWatchSession({
    required this.timeout,
    required this.onTimeout,
  });

  final Duration timeout;
  final void Function() onTimeout;

  Timer? _timer;
  bool _disposed = false;

  void start() {
    _armTimer();
  }

  void markActivity() {
    if (_disposed) return;
    _armTimer();
  }

  void noteSoftError() {
    if (_disposed) return;
    _armTimer();
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
  }

  void _armTimer() {
    _timer?.cancel();
    _timer = Timer(timeout, () {
      if (_disposed) return;
      _disposed = true;
      _timer = null;
      onTimeout();
    });
  }
}

class _TransferProgressWriteState {
  int lastWriteTimeMs = 0;
  int lastUiUpdateTimeMs = 0;
  double lastWrittenProgress = -1.0;
}

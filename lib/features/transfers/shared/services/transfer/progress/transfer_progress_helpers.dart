import 'dart:async';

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

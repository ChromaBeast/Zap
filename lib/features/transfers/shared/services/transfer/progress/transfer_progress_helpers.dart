import 'dart:async';

class TransferProgressThrottleGate {
  static const double _writeThreshold = 0.01;
  static const int _minTimeBetweenWritesMs = 500;

  final Map<String, _TransferProgressWriteState> _states = {};

  void reset(String transferId) {
    _states[transferId] = _TransferProgressWriteState();
  }

  bool shouldWrite(
    String transferId,
    double progress, {
    required int nowMs,
  }) {
    final state = _states.putIfAbsent(
      transferId,
      _TransferProgressWriteState.new,
    );

    if (progress >= 1.0) {
      return true;
    }

    final progressDiff = progress - state.lastWrittenProgress;
    final timeSinceLastWrite = nowMs - state.lastWriteTimeMs;
    return progressDiff >= _writeThreshold &&
        timeSinceLastWrite >= _minTimeBetweenWritesMs;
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
  double lastWrittenProgress = -1.0;
}

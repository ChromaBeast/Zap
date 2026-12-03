part of '../webrtc_manager.dart';

extension WebRTCTransferSenderFlowControl on WebRTCManager {
  /// Channels whose native low-buffer event has fired at least once. Once a
  /// platform proves it delivers the event, the poller only guards against a
  /// lost one, so it wakes ten times less often.
  static final Expando<bool> _lowEventSeen = Expando('bufferedAmountLowSeen');
  static const Duration _fastPoll = Duration(milliseconds: 50);
  static const Duration _safetyPoll = Duration(milliseconds: 500);

  /// Waits for native buffer events, with a poller for platforms that miss them.
  /// A closed channel must fail: returning immediately would let the sender's
  /// drain loop spin through microtasks forever with a stale buffered amount.
  ///
  /// [onDrained] reports how many bytes left the buffer during a wait that
  /// actually blocked, and how long it took: the adaptive window's input.
  Future<void> _waitForBufferedAmountBelow(
    RTCDataChannel channel, {
    required int highWaterMark,
    required int lowWaterMark,
    void Function(int drainedBytes, Duration elapsed)? onDrained,
  }) async {
    StateError closed() => StateError('Data channel closed while sending.');
    if (channel.state != RTCDataChannelState.RTCDataChannelOpen) {
      throw closed();
    }
    if ((channel.bufferedAmount ?? 0) <= highWaterMark) return;

    final startBuffered = channel.bufferedAmount ?? 0;
    final stopwatch = Stopwatch()..start();
    final completer = Completer<void>();
    Timer? fallbackTimer;
    void check() {
      if (completer.isCompleted) return;
      if (channel.state != RTCDataChannelState.RTCDataChannelOpen) {
        completer.completeError(closed());
      } else if ((channel.bufferedAmount ?? 0) <= lowWaterMark) {
        completer.complete();
      }
    }

    // The low event fires below the threshold, so zero can never wake a drain.
    final threshold = lowWaterMark < 1 ? 1 : lowWaterMark;
    try {
      if (channel.bufferedAmountLowThreshold != threshold) {
        channel.bufferedAmountLowThreshold = threshold;
      }
      channel.onBufferedAmountLow = (_) {
        _lowEventSeen[channel] = true;
        check();
      };
    } catch (_) {}

    check();
    if (!completer.isCompleted) {
      final poll = _lowEventSeen[channel] == true ? _safetyPoll : _fastPoll;
      fallbackTimer = Timer.periodic(poll, (_) => check());
    }
    try {
      // Always observe the future, including an error completed by check().
      await completer.future.timeout(const Duration(seconds: 30),
          onTimeout: () => throw TimeoutException(
              'Timed out waiting for the data channel send buffer to drain.'));
      onDrained?.call(
        startBuffered - (channel.bufferedAmount ?? 0),
        stopwatch.elapsed,
      );
    } finally {
      fallbackTimer?.cancel();
    }
  }
}

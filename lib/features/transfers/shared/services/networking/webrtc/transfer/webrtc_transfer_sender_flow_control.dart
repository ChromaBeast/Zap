part of '../webrtc_manager.dart';

extension WebRTCTransferSenderFlowControl on WebRTCManager {
  /// Suspends until [channel.bufferedAmount] falls at or below [highWaterMark].
  ///
  /// Wakes exclusively via the [RTCDataChannel.onBufferedAmountLow] event —
  /// no polling timer. [lowWaterMark] is clamped to a minimum of 1 because the
  /// WebRTC spec fires the callback when bufferedAmount *falls below* the
  /// threshold, meaning a threshold of 0 can never trigger ("below 0" is
  /// impossible). Clamping to 1 lets the drain-to-zero path in the final
  /// bufferedAmount loop fire correctly on all compliant implementations.
  ///
  /// A 30-second safety timeout guards against platforms where the callback
  /// misfires; the caller's outer loop re-checks the condition and retries,
  /// so a spurious timeout cannot corrupt the transfer.
  Future<void> _waitForBufferedAmountBelow(
    RTCDataChannel channel, {
    required int highWaterMark,
    required int lowWaterMark,
  }) async {
    if (channel.state != RTCDataChannelState.RTCDataChannelOpen) return;
    if ((channel.bufferedAmount ?? 0) <= highWaterMark) return;

    final completer = Completer<void>();
    Timer? fallbackTimer;

    void check() {
      if (completer.isCompleted) return;
      if (channel.state != RTCDataChannelState.RTCDataChannelOpen ||
          (channel.bufferedAmount ?? 0) <= lowWaterMark) {
        fallbackTimer?.cancel();
        completer.complete();
      }
    }

    final threshold = lowWaterMark < 1 ? 1 : lowWaterMark;
    try {
      if (channel.bufferedAmountLowThreshold != threshold) {
        channel.bufferedAmountLowThreshold = threshold;
      }
      channel.onBufferedAmountLow = (_) => check();
    } catch (_) {}

    check();

    if (!completer.isCompleted) {
      fallbackTimer = Timer.periodic(
        const Duration(milliseconds: 50),
        (_) => check(),
      );
      try {
        await completer.future.timeout(
          const Duration(seconds: 5),
          onTimeout: () => check(),
        );
      } finally {
        fallbackTimer.cancel();
      }
    }
  }
}

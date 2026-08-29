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

    // Threshold 0 → "below 0" never fires; clamp to 1 so draining to zero
    // triggers the callback on all compliant implementations.
    final threshold = lowWaterMark < 1 ? 1 : lowWaterMark;
    try {
      channel.bufferedAmountLowThreshold = threshold;
      channel.onBufferedAmountLow = (_) {
        if (!completer.isCompleted) completer.complete();
      };
    } catch (_) {}

    await completer.future.timeout(
      const Duration(seconds: 30),
      onTimeout: () {},
    );
  }
}

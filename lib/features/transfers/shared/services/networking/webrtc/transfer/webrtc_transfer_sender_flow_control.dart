part of '../webrtc_manager.dart';

extension WebRTCTransferSenderFlowControl on WebRTCManager {
  Future<void> _waitForBufferedAmountBelow(
    RTCDataChannel channel, {
    required int highWaterMark,
    required int lowWaterMark,
  }) async {
    if (channel.state != RTCDataChannelState.RTCDataChannelOpen) return;
    if ((channel.bufferedAmount ?? 0) <= highWaterMark) return;

    final completer = Completer<void>();
    late final Timer pollTimer;

    void completeIfReady() {
      if (completer.isCompleted) return;
      if (channel.state != RTCDataChannelState.RTCDataChannelOpen ||
          (channel.bufferedAmount ?? 0) <= lowWaterMark) {
        pollTimer.cancel();
        completer.complete();
      }
    }

    try {
      if (channel.bufferedAmountLowThreshold != lowWaterMark) {
        channel.bufferedAmountLowThreshold = lowWaterMark;
      }
      channel.onBufferedAmountLow = (_) => completeIfReady();
    } catch (_) {}

    pollTimer = Timer.periodic(const Duration(milliseconds: 25), (_) {
      completeIfReady();
    });

    try {
      await completer.future.timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          pollTimer.cancel();
        },
      );
    } finally {
      pollTimer.cancel();
    }
  }
}

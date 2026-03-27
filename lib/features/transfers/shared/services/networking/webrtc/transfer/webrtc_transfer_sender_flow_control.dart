part of '../webrtc_manager.dart';

extension WebRTCTransferSenderFlowControl on WebRTCManager {
  Future<void> _waitForBufferedAmountBelow(
    RTCDataChannel channel, {
    required int highWaterMark,
    required int lowWaterMark,
  }) async {
    if ((channel.bufferedAmount ?? 0) <= highWaterMark) return;

    final previousThreshold = channel.bufferedAmountLowThreshold;
    final previousOnBufferedAmountLow = channel.onBufferedAmountLow;
    final completer = Completer<void>();

    void completeIfReady([int? _]) {
      if (!completer.isCompleted &&
          (channel.bufferedAmount ?? 0) <= lowWaterMark) {
        completer.complete();
      }
    }

    channel.bufferedAmountLowThreshold = lowWaterMark;
    channel.onBufferedAmountLow = (amount) {
      previousOnBufferedAmountLow?.call(amount);
      completeIfReady(amount);
    };

    try {
      while ((channel.bufferedAmount ?? 0) > highWaterMark) {
        await Future.any([
          completer.future,
          Future<void>.delayed(const Duration(milliseconds: 10)),
        ]);
        completeIfReady();
      }
    } finally {
      channel.bufferedAmountLowThreshold = previousThreshold;
      channel.onBufferedAmountLow = previousOnBufferedAmountLow;
    }
  }
}

part of '../webrtc_manager.dart';

extension WebRTCTransferSenderFlowControl on WebRTCManager {
  Future<void> _waitForBufferedAmountBelow(
    RTCDataChannel channel, {
    required int highWaterMark,
    required int lowWaterMark,
  }) async {
    if (channel.state != RTCDataChannelState.RTCDataChannelOpen) return;
    if ((channel.bufferedAmount ?? 0) <= highWaterMark) return;

    final previousThreshold = channel.bufferedAmountLowThreshold;
    final previousOnBufferedAmountLow = channel.onBufferedAmountLow;
    final completer = Completer<void>();

    void completeIfReady([int? _]) {
      if (completer.isCompleted) return;
      if (channel.state != RTCDataChannelState.RTCDataChannelOpen) {
        completer.complete();
        return;
      }
      if ((channel.bufferedAmount ?? 0) <= lowWaterMark) {
        completer.complete();
      }
    }

    try {
      try {
        channel.bufferedAmountLowThreshold = lowWaterMark;
        channel.onBufferedAmountLow = (amount) {
          if (channel.state == RTCDataChannelState.RTCDataChannelOpen) {
            previousOnBufferedAmountLow?.call(amount);
          }
          completeIfReady(amount);
        };
      } catch (_) {
        return;
      }

      while (channel.state == RTCDataChannelState.RTCDataChannelOpen &&
          (channel.bufferedAmount ?? 0) > highWaterMark) {
        await Future.any([
          completer.future,
          Future<void>.delayed(const Duration(milliseconds: 10)),
        ]);
        completeIfReady();
      }
    } finally {
      if (channel.state == RTCDataChannelState.RTCDataChannelOpen) {
        try {
          channel.bufferedAmountLowThreshold = previousThreshold;
        } catch (_) {}
        try {
          channel.onBufferedAmountLow = previousOnBufferedAmountLow;
        } catch (_) {}
      }
    }
  }
}

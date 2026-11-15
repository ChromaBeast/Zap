part of '../webrtc_manager.dart';

/// libwebrtc refuses a data-channel send once more than 16 MiB is queued, and
/// the sender adds one frame after each wait, so no window may reach it.
const int _maxSendWindowBytes = 15 * 1024 * 1024;

class _WebRTCSendTuning {
  const _WebRTCSendTuning({
    required this.chunkSize,
    required this.highWaterMark,
    required this.lowWaterMark,
    required this.windowFloor,
    required this.windowCeiling,
  });

  final int chunkSize;

  /// Starting send window, and the basis of the receiver's backpressure marks.
  final int highWaterMark;
  final int lowWaterMark;

  /// Bounds for the adaptive window: the floor keeps a fast but bursty link
  /// fed, the ceiling caps how far a send can run ahead of the wire.
  final int windowFloor;
  final int windowCeiling;

  WebRTCAdaptiveSendWindow newWindow() => WebRTCAdaptiveSendWindow(
        floor: windowFloor,
        ceiling: windowCeiling,
        initial: highWaterMark,
      );
}

_WebRTCSendTuning _sendTuningForProfile(
  WebRTCConnectionProfile connectionProfile,
) {
  switch (connectionProfile) {
    case WebRTCConnectionProfile.lanOptimized:
      return const _WebRTCSendTuning(
        chunkSize: 256 * 1024,
        highWaterMark: 16 * 1024 * 1024,
        lowWaterMark: 4 * 1024 * 1024,
        windowFloor: 4 * 1024 * 1024,
        windowCeiling: _maxSendWindowBytes,
      );
    case WebRTCConnectionProfile.relayOptimized:
      return const _WebRTCSendTuning(
        chunkSize: 128 * 1024,
        highWaterMark: 2 * 1024 * 1024,
        lowWaterMark: 512 * 1024,
        windowFloor: 256 * 1024,
        windowCeiling: 8 * 1024 * 1024,
      );
    case WebRTCConnectionProfile.balanced:
      return const _WebRTCSendTuning(
        chunkSize: 128 * 1024,
        highWaterMark: 4 * 1024 * 1024,
        lowWaterMark: 1024 * 1024,
        windowFloor: 1024 * 1024,
        windowCeiling: _maxSendWindowBytes,
      );
  }
}

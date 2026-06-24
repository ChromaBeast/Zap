part of '../webrtc_manager.dart';

class _WebRTCSendTuning {
  const _WebRTCSendTuning({
    required this.chunkSize,
    required this.highWaterMark,
    required this.lowWaterMark,
  });

  final int chunkSize;
  final int highWaterMark;
  final int lowWaterMark;
}

_WebRTCSendTuning _sendTuningForProfile(
  WebRTCConnectionProfile connectionProfile,
) {
  switch (connectionProfile) {
    case WebRTCConnectionProfile.lanOptimized:
      return const _WebRTCSendTuning(
        chunkSize: 256 * 1024,
        highWaterMark: 32 * 1024 * 1024,
        lowWaterMark: 8 * 1024 * 1024,
      );
    case WebRTCConnectionProfile.relayOptimized:
      return const _WebRTCSendTuning(
        chunkSize: 64 * 1024,
        highWaterMark: 8 * 1024 * 1024,
        lowWaterMark: 2 * 1024 * 1024,
      );
    case WebRTCConnectionProfile.balanced:
      return const _WebRTCSendTuning(
        chunkSize: 128 * 1024,
        highWaterMark: 16 * 1024 * 1024,
        lowWaterMark: 4 * 1024 * 1024,
      );
  }
}

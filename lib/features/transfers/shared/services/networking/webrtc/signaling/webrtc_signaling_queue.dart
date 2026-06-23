part of 'webrtc_signaling_service.dart';

class _QueuedCandidateBatch {
  _QueuedCandidateBatch({
    required this.targetUserId,
    required this.targetDeviceId,
    required this.senderDeviceId,
    required this.transferId,
    required this.allowBatching,
    required this.candidates,
  });

  final String targetUserId;
  final String targetDeviceId;
  final String senderDeviceId;
  final String transferId;
  final bool allowBatching;
  final List<WebRTCIceCandidateSignal> candidates;
}

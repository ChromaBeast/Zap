part of 'webrtc_signaling_models.dart';

class WebRTCIceCandidateSignal extends WebRTCSignalMessage {
  final String candidate;
  final String? sdpMid;
  final int? sdpMLineIndex;

  const WebRTCIceCandidateSignal({
    required super.senderId,
    required super.senderDeviceId,
    required super.transferId,
    required super.timestamp,
    required this.candidate,
    required this.sdpMid,
    required this.sdpMLineIndex,
  }) : super(type: 'candidate');

  factory WebRTCIceCandidateSignal.fromMap(Map<String, dynamic> data) {
    final sdpMLineIndex = data['sdpMLineIndex'];
    return WebRTCIceCandidateSignal(
      senderId: WebRTCSignalMessage._requireString(data, 'senderId'),
      senderDeviceId:
          WebRTCSignalMessage._requireString(data, 'senderDeviceId'),
      transferId: WebRTCSignalMessage._requireString(data, 'transferId'),
      timestamp: WebRTCSignalMessage._readTimestamp(data),
      candidate: WebRTCSignalMessage._requireString(data, 'candidate'),
      sdpMid: data['sdpMid'] as String?,
      sdpMLineIndex: sdpMLineIndex is int
          ? sdpMLineIndex
          : sdpMLineIndex is num
              ? sdpMLineIndex.toInt()
              : null,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'candidate': candidate,
      'sdpMid': sdpMid,
      'sdpMLineIndex': sdpMLineIndex,
    };
  }
}

class WebRTCIceCandidateBatchSignal extends WebRTCSignalMessage {
  final List<WebRTCIceCandidateSignal> candidates;

  const WebRTCIceCandidateBatchSignal({
    required super.senderId,
    required super.senderDeviceId,
    required super.transferId,
    required super.timestamp,
    required this.candidates,
  }) : super(type: 'candidate_batch');

  factory WebRTCIceCandidateBatchSignal.fromMap(Map<String, dynamic> data) {
    final rawCandidates = data['candidates'];
    if (rawCandidates is! List) {
      throw const WebRTCSignalParseException(
        'Missing or invalid "candidates"',
      );
    }

    final transferId = WebRTCSignalMessage._requireString(data, 'transferId');
    final senderId = WebRTCSignalMessage._requireString(data, 'senderId');
    final senderDeviceId =
        WebRTCSignalMessage._requireString(data, 'senderDeviceId');
    final timestamp = WebRTCSignalMessage._readTimestamp(data);
    final candidates = rawCandidates.map((rawCandidate) {
      if (rawCandidate is! Map) {
        throw const WebRTCSignalParseException(
          'Candidate batch entry must be a map',
        );
      }
      final candidateData = <String, dynamic>{
        'type': 'candidate',
        'senderId': senderId,
        'senderDeviceId': senderDeviceId,
        'transferId': transferId,
        'ts': timestamp,
        ...Map<String, dynamic>.from(rawCandidate),
      };
      return WebRTCIceCandidateSignal.fromMap(candidateData);
    }).toList(growable: false);

    return WebRTCIceCandidateBatchSignal(
      senderId: senderId,
      senderDeviceId: senderDeviceId,
      transferId: transferId,
      timestamp: timestamp,
      candidates: candidates,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'candidates': candidates
          .map((candidate) => {
                'candidate': candidate.candidate,
                'sdpMid': candidate.sdpMid,
                'sdpMLineIndex': candidate.sdpMLineIndex,
              })
          .toList(growable: false),
    };
  }
}

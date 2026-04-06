class WebRTCSignalParseException implements Exception {
  final String message;

  const WebRTCSignalParseException(this.message);

  @override
  String toString() => 'WebRTCSignalParseException: $message';
}

abstract class WebRTCSignalMessage {
  final String type;
  final String senderId;
  final String senderDeviceId;
  final String transferId;
  final int timestamp;

  const WebRTCSignalMessage({
    required this.type,
    required this.senderId,
    required this.senderDeviceId,
    required this.transferId,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'senderId': senderId,
      'senderDeviceId': senderDeviceId,
      'transferId': transferId,
      'ts': timestamp,
    };
  }

  static WebRTCSignalMessage fromMap(Map<dynamic, dynamic> raw) {
    final data = Map<String, dynamic>.from(raw);
    final type = _requireString(data, 'type');

    switch (type) {
      case 'offer':
        return WebRTCOfferSignal.fromMap(data);
      case 'answer':
        return WebRTCAnswerSignal.fromMap(data);
      case 'candidate':
        return WebRTCIceCandidateSignal.fromMap(data);
      case 'candidate_batch':
        return WebRTCIceCandidateBatchSignal.fromMap(data);
      default:
        throw WebRTCSignalParseException('Unsupported signal type: $type');
    }
  }

  static bool _readBool(Map<String, dynamic> data, String key) {
    return data[key] == true;
  }

  static String _requireString(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is String && value.trim().isNotEmpty) {
      return value;
    }
    throw WebRTCSignalParseException('Missing or invalid "$key"');
  }

  static int _readTimestamp(Map<String, dynamic> data) {
    final value = data['ts'];
    if (value is int) return value;
    if (value is num) return value.toInt();
    return 0;
  }
}

const bool webRtcSupportsCandidateBatching = true;

class WebRTCOfferSignal extends WebRTCSignalMessage {
  final String sdp;
  final String sdpType;
  final bool supportsCandidateBatching;

  const WebRTCOfferSignal({
    required super.senderId,
    required super.senderDeviceId,
    required super.transferId,
    required super.timestamp,
    required this.sdp,
    required this.sdpType,
    this.supportsCandidateBatching = false,
  }) : super(type: 'offer');

  factory WebRTCOfferSignal.fromMap(Map<String, dynamic> data) {
    return WebRTCOfferSignal(
      senderId: WebRTCSignalMessage._requireString(data, 'senderId'),
      senderDeviceId:
          WebRTCSignalMessage._requireString(data, 'senderDeviceId'),
      transferId: WebRTCSignalMessage._requireString(data, 'transferId'),
      timestamp: WebRTCSignalMessage._readTimestamp(data),
      sdp: WebRTCSignalMessage._requireString(data, 'sdp'),
      sdpType: WebRTCSignalMessage._requireString(data, 'sdpType'),
      supportsCandidateBatching:
          WebRTCSignalMessage._readBool(data, 'supportsCandidateBatching'),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'sdp': sdp,
      'sdpType': sdpType,
      'supportsCandidateBatching': supportsCandidateBatching,
    };
  }
}

class WebRTCAnswerSignal extends WebRTCSignalMessage {
  final String sdp;
  final String sdpType;
  final bool supportsCandidateBatching;

  const WebRTCAnswerSignal({
    required super.senderId,
    required super.senderDeviceId,
    required super.transferId,
    required super.timestamp,
    required this.sdp,
    required this.sdpType,
    this.supportsCandidateBatching = false,
  }) : super(type: 'answer');

  factory WebRTCAnswerSignal.fromMap(Map<String, dynamic> data) {
    return WebRTCAnswerSignal(
      senderId: WebRTCSignalMessage._requireString(data, 'senderId'),
      senderDeviceId:
          WebRTCSignalMessage._requireString(data, 'senderDeviceId'),
      transferId: WebRTCSignalMessage._requireString(data, 'transferId'),
      timestamp: WebRTCSignalMessage._readTimestamp(data),
      sdp: WebRTCSignalMessage._requireString(data, 'sdp'),
      sdpType: WebRTCSignalMessage._requireString(data, 'sdpType'),
      supportsCandidateBatching:
          WebRTCSignalMessage._readBool(data, 'supportsCandidateBatching'),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'sdp': sdp,
      'sdpType': sdpType,
      'supportsCandidateBatching': supportsCandidateBatching,
    };
  }
}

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

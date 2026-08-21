part 'webrtc_signaling_candidate_models.dart';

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
const bool webRtcSupportsNegotiatedDataChannel = true;

class WebRTCOfferSignal extends WebRTCSignalMessage {
  final String sdp;
  final String sdpType;
  final bool supportsCandidateBatching;
  final bool supportsNegotiatedDc;

  const WebRTCOfferSignal({
    required super.senderId,
    required super.senderDeviceId,
    required super.transferId,
    required super.timestamp,
    required this.sdp,
    required this.sdpType,
    this.supportsCandidateBatching = false,
    this.supportsNegotiatedDc = false,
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
      supportsNegotiatedDc:
          WebRTCSignalMessage._readBool(data, 'supportsNegotiatedDc'),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'sdp': sdp,
      'sdpType': sdpType,
      'supportsCandidateBatching': supportsCandidateBatching,
      'supportsNegotiatedDc': supportsNegotiatedDc,
    };
  }
}

class WebRTCAnswerSignal extends WebRTCSignalMessage {
  final String sdp;
  final String sdpType;
  final bool supportsCandidateBatching;
  final bool supportsNegotiatedDc;

  const WebRTCAnswerSignal({
    required super.senderId,
    required super.senderDeviceId,
    required super.transferId,
    required super.timestamp,
    required this.sdp,
    required this.sdpType,
    this.supportsCandidateBatching = false,
    this.supportsNegotiatedDc = false,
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
      supportsNegotiatedDc:
          WebRTCSignalMessage._readBool(data, 'supportsNegotiatedDc'),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'sdp': sdp,
      'sdpType': sdpType,
      'supportsCandidateBatching': supportsCandidateBatching,
      'supportsNegotiatedDc': supportsNegotiatedDc,
    };
  }
}

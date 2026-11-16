import 'package:flutter/foundation.dart' show kIsWeb;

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

/// The peer accepts `hashInEnd` metadata and reads the SHA-256 from `end`.
const String webRtcFeatureTrailerHash = 'trailerHash';

/// The peer inflates `streamCompression: gzip` payloads frame by frame.
const String webRtcFeatureGzipStream = 'gzipStream';

/// The peer can move a friend transfer's file bytes over an encrypted direct
/// TCP socket negotiated on the data channel; see `lan/`.
const String webRtcFeatureLanFastPath = 'lanFastPath';

/// Transfer features this build can receive. Advertised in offers and answers
/// as a comma-separated string (an RTDB list round-trips as a map), so an older
/// peer simply never sees a feature it does not know and gets today's wire
/// format. Web has no zlib, so it cannot inflate a streamed payload.
String get webRtcLocalTransferFeatures => [
      webRtcFeatureTrailerHash,
      if (!kIsWeb) webRtcFeatureGzipStream,
      if (!kIsWeb) webRtcFeatureLanFastPath,
    ].join(',');

Set<String> parseWebRtcTransferFeatures(Object? raw) {
  if (raw is! String || raw.isEmpty) return const <String>{};
  return raw
      .split(',')
      .map((feature) => feature.trim())
      .where((feature) => feature.isNotEmpty)
      .toSet();
}

class WebRTCOfferSignal extends WebRTCSignalMessage {
  final String sdp;
  final String sdpType;
  final bool supportsCandidateBatching;
  final bool supportsNegotiatedDc;
  final Set<String> transferFeatures;

  const WebRTCOfferSignal({
    required super.senderId,
    required super.senderDeviceId,
    required super.transferId,
    required super.timestamp,
    required this.sdp,
    required this.sdpType,
    this.supportsCandidateBatching = false,
    this.supportsNegotiatedDc = false,
    this.transferFeatures = const <String>{},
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
      transferFeatures: parseWebRtcTransferFeatures(data['transferFeatures']),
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
      if (transferFeatures.isNotEmpty)
        'transferFeatures': transferFeatures.join(','),
    };
  }
}

class WebRTCAnswerSignal extends WebRTCSignalMessage {
  final String sdp;
  final String sdpType;
  final bool supportsCandidateBatching;
  final bool supportsNegotiatedDc;
  final Set<String> transferFeatures;

  const WebRTCAnswerSignal({
    required super.senderId,
    required super.senderDeviceId,
    required super.transferId,
    required super.timestamp,
    required this.sdp,
    required this.sdpType,
    this.supportsCandidateBatching = false,
    this.supportsNegotiatedDc = false,
    this.transferFeatures = const <String>{},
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
      transferFeatures: parseWebRtcTransferFeatures(data['transferFeatures']),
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
      if (transferFeatures.isNotEmpty)
        'transferFeatures': transferFeatures.join(','),
    };
  }
}

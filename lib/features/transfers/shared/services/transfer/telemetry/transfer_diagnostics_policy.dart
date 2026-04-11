import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

const bool _enableVerboseTransferDiagnostics = bool.fromEnvironment(
  'UNISHARE_ENABLE_VERBOSE_TRANSFER_DIAGNOSTICS',
  defaultValue: false,
);

class TransferDiagnosticsPolicy {
  static bool get verboseLogging =>
      kDebugMode && _enableVerboseTransferDiagnostics;

  static bool get allowPrettyLogs => verboseLogging;

  static String publicId(String? rawId) {
    if (rawId == null || rawId.isEmpty) return '';
    if (verboseLogging) return rawId;
    return sha256.convert(utf8.encode(rawId)).toString().substring(0, 12);
  }

  static Map<String, dynamic> sanitizePayload(
    Map<String, dynamic> payload, {
    String? transferId,
  }) {
    if (verboseLogging) {
      return Map<String, dynamic>.from(payload);
    }

    final sanitized = <String, dynamic>{
      if (transferId != null && transferId.isNotEmpty)
        'transferHash': publicId(transferId),
    };

    void keep(String key, {String? rename}) {
      final value = payload[key];
      if (value == null) return;
      sanitized[rename ?? key] = value;
    }

    keep('sessionId', rename: 'sessionHash');
    if (sanitized['sessionHash'] is String) {
      sanitized['sessionHash'] = publicId(sanitized['sessionHash'] as String);
    }
    keep('initiator');
    keep('connectionState');
    keep('iceConnectionState');
    keep('iceGatheringState');
    keep('dataChannelState');
    keep('route');
    keep('connectionProfile');
    keep('iceTransportPolicy');
    keep('iceCandidatePoolSize');
    keep('cacheHit');
    keep('cacheAgeMs');
    keep('elapsedMs');
    keep('sinceStartMs');
    keep('sincePreviousMs');
    keep('turnRefreshElapsedMs');
    keep('configBuildElapsedMs');
    keep('turnServerGroup');
    keep('turnRegion');
    keep('turnUrlCount');
    keep('forceRelay');
    keep('allowPrivateHostCandidates');
    keep('compressed');
    keep('receivedBytes');
    keep('expectedBytes');
    keep('bytesSent');
    keep('bytesReceived');
    keep('candidateType');
    keep('candidateProtocol');
    keep('disposition');
    keep('status', rename: 'result');
    keep('outcome', rename: 'result');
    keep('reason');

    final detail = payload['detail']?.toString();
    if (detail != null && detail.isNotEmpty) {
      sanitized['detailCode'] = _normalizeCode(detail);
    }
    final error = payload['error']?.toString();
    if (error != null && error.isNotEmpty) {
      sanitized['errorCode'] = _normalizeCode(error);
    }
    return sanitized;
  }

  static String _normalizeCode(String input) {
    final lowered = input.trim().toLowerCase();
    final compact = lowered.replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    if (compact.isEmpty) return 'unknown';
    if (compact.length <= 64) return compact;
    return compact.substring(0, 64);
  }
}

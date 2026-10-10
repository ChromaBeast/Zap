import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/models/share_content_kind.dart';

class IncomingTransferMetadata {
  final ShareContentKind contentKind;
  final String fileName;
  final int size;
  final String? transferId;
  final bool compressed;
  final String? relativePath;
  final String? sha256;

  const IncomingTransferMetadata({
    required this.fileName,
    required this.size,
    required this.transferId,
    required this.compressed,
    this.relativePath,
    this.sha256,
    this.contentKind = ShareContentKind.file,
  });

  factory IncomingTransferMetadata.fromMap(Map<String, dynamic> data) {
    final rawName = data['name'];
    final rawSize = data['size'];
    final rawTransferId = data['id'];
    final rawCompressed = data['compressed'];
    final rawRelativePath = data['relativePath'];
    final rawSha256 = data['sha256'];

    if (rawName is! String || rawName.trim().isEmpty) {
      throw FormatException(
          'Incoming transfer metadata is missing a file name');
    }
    if (rawSize is! num || rawSize.toInt() < 0) {
      throw FormatException('Incoming transfer metadata has an invalid size');
    }
    if (rawTransferId != null &&
        (rawTransferId is! String || rawTransferId.trim().isEmpty)) {
      throw FormatException('Incoming transfer metadata has an invalid id');
    }
    if (rawRelativePath != null &&
        (rawRelativePath is! String || rawRelativePath.trim().isEmpty)) {
      throw FormatException(
          'Incoming transfer metadata has an invalid relativePath');
    }
    if (rawSha256 != null &&
        (rawSha256 is! String || rawSha256.trim().isEmpty)) {
      throw FormatException('Incoming transfer metadata has an invalid sha256');
    }
    if (rawCompressed != null && rawCompressed is! bool) {
      throw FormatException(
          'Incoming transfer metadata has an invalid compressed flag');
    }

    return IncomingTransferMetadata(
      contentKind: parseShareContentKind(data['contentKind']),
      fileName: rawName.trim(),
      size: rawSize.toInt(),
      transferId: rawTransferId as String?,
      compressed: rawCompressed == true,
      relativePath: rawRelativePath as String?,
      sha256: rawSha256 as String?,
    );
  }
}

class WebRTCTransferFinalization {
  const WebRTCTransferFinalization({
    required this.transferId,
    required this.status,
    this.path,
    this.detail,
    this.actor,
    this.reason,
  });

  final String transferId;
  final String status;
  final String? path;
  final String? detail;
  final String? actor;
  final String? reason;

  bool get isCompleted => status == 'completed';
  bool get isSkipped => status == 'skipped';
  bool get isFailed => status == 'failed';
  bool get isCancelled => status == 'cancelled';

  factory WebRTCTransferFinalization.fromMap(Map<String, dynamic> data) {
    final rawTransferId = data['id'];
    final rawStatus = data['status'];
    final rawPath = data['path'];
    final rawDetail = data['detail'];
    final rawActor = data['actor'];
    final rawReason = data['reason'];

    if (rawTransferId is! String || rawTransferId.trim().isEmpty) {
      throw FormatException('Incoming transfer finalization has an invalid id');
    }
    if (rawStatus is! String || rawStatus.trim().isEmpty) {
      throw FormatException(
          'Incoming transfer finalization has an invalid status');
    }
    if (rawPath != null && (rawPath is! String || rawPath.trim().isEmpty)) {
      throw FormatException(
          'Incoming transfer finalization has an invalid path');
    }
    if (rawDetail != null &&
        (rawDetail is! String || rawDetail.trim().isEmpty)) {
      throw FormatException(
          'Incoming transfer finalization has an invalid detail');
    }
    if (rawActor != null && (rawActor is! String || rawActor.trim().isEmpty)) {
      throw FormatException(
          'Incoming transfer finalization has an invalid actor');
    }
    if (rawReason != null &&
        (rawReason is! String || rawReason.trim().isEmpty)) {
      throw FormatException(
          'Incoming transfer finalization has an invalid reason');
    }

    return WebRTCTransferFinalization(
      transferId: rawTransferId.trim(),
      status: rawStatus.trim(),
      path: rawPath as String?,
      detail: rawDetail as String?,
      actor: rawActor as String?,
      reason: rawReason as String?,
    );
  }

  Map<String, dynamic> toMessage() {
    return {
      'type': 'receive_finalized',
      'id': transferId,
      'status': status,
      if (detail != null) 'detail': detail,
      if (actor != null) 'actor': actor,
      if (reason != null) 'reason': reason,
    };
  }
}

class WebRTCTransferCancelledException implements Exception {
  const WebRTCTransferCancelledException(this.finalization);

  final WebRTCTransferFinalization finalization;

  @override
  String toString() =>
      'WebRTCTransferCancelledException(status=${finalization.status}, '
      'transferId=${finalization.transferId}, actor=${finalization.actor}, '
      'reason=${finalization.reason})';
}

enum WebRTCConnectionRoute {
  unknown,
  localNetwork,
  directInternet,
  relayed,
}

extension WebRTCConnectionRouteX on WebRTCConnectionRoute {
  String get label {
    switch (this) {
      case WebRTCConnectionRoute.localNetwork:
        return AppCopy.text('ui993a9730');
      case WebRTCConnectionRoute.directInternet:
        return AppCopy.text('ui7bfbbbbc');
      case WebRTCConnectionRoute.relayed:
        return AppCopy.text('uibeea5c62');
      case WebRTCConnectionRoute.unknown:
        return AppCopy.text('uicc200e59');
    }
  }
}

enum WebRTCTransportPreference {
  preferDirect,
  preferRelay,
}

enum WebRTCConnectionProfile {
  balanced,
  lanOptimized,
  relayOptimized,
}

extension WebRTCConnectionProfileX on WebRTCConnectionProfile {
  String get label {
    switch (this) {
      case WebRTCConnectionProfile.balanced:
        return AppCopy.text('uic0cc603d');
      case WebRTCConnectionProfile.lanOptimized:
        return AppCopy.text('uie7f50dc1');
      case WebRTCConnectionProfile.relayOptimized:
        return AppCopy.text('ui55e92233');
    }
  }
}

class WebRTCConnectionAttempt {
  final bool forceRelay;
  final String waitingStatus;
  final String retryStatus;
  final String retryDetail;

  const WebRTCConnectionAttempt({
    required this.forceRelay,
    required this.waitingStatus,
    required this.retryStatus,
    required this.retryDetail,
  });
}

class WebRTCConnectionStrategy {
  static List<WebRTCConnectionAttempt> attemptsFor(
      WebRTCTransportPreference preference) {
    switch (preference) {
      case WebRTCTransportPreference.preferRelay:
        return const [
          WebRTCConnectionAttempt(
            forceRelay: false,
            waitingStatus: 'Connecting…',
            retryStatus: 'Retrying (relay)…',
            retryDetail: 'Attempting TURN fallback.',
          ),
        ];
      case WebRTCTransportPreference.preferDirect:
        return const [
          WebRTCConnectionAttempt(
            forceRelay: false,
            waitingStatus: 'Connecting…',
            retryStatus: 'Retrying (relay)…',
            retryDetail: 'Attempting TURN fallback.',
          ),
        ];
    }
  }

  static List<WebRTCConnectionAttempt> relayOnlyAttempts() {
    return const [
      WebRTCConnectionAttempt(
        forceRelay: true,
        waitingStatus: 'Connecting (relay)…',
        retryStatus: 'Retrying (direct)…',
        retryDetail: 'Trying direct ICE candidates as fallback.',
      ),
    ];
  }
}

class IncomingTransferRequest {
  final String fileName;
  final String deviceId;
  final int size;
  final String transferId;
  final String? remoteUserId;
  final String? relativePath;
  final String? sha256;

  const IncomingTransferRequest({
    required this.fileName,
    required this.deviceId,
    required this.size,
    required this.transferId,
    required this.remoteUserId,
    this.relativePath,
    this.sha256,
  });
}

class WebRTCDebugEvent {
  final String stage;
  final DateTime timestamp;
  final String? transferId;
  final Map<String, dynamic> data;

  const WebRTCDebugEvent({
    required this.stage,
    required this.timestamp,
    this.transferId,
    this.data = const {},
  });

  Map<String, dynamic> toJson() {
    return {
      'stage': stage,
      'timestamp': timestamp.toIso8601String(),
      if (transferId != null) 'transferId': transferId,
      ...data,
    };
  }
}

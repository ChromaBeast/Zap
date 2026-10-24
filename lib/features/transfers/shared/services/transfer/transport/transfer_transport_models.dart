import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';

enum AutoTransferTargetKind {
  device,
  friend,
  nearbyPeer,
}

enum TransportFailureReason {
  unsupported,
  unavailable,
  timeout,
  rejected,
  failed,
}

class AutoTransferTarget {
  const AutoTransferTarget._({
    required this.kind,
    this.device,
    this.friend,
    this.nearbyPeer,
    this.recipientUid,
    this.recipientDeviceId,
    required this.displayName,
  });

  factory AutoTransferTarget.device(
    DeviceModel device, {
    required String ownerUid,
  }) {
    return AutoTransferTarget._(
      kind: AutoTransferTargetKind.device,
      device: device,
      recipientUid: ownerUid,
      recipientDeviceId: device.id,
      displayName: device.name,
    );
  }

  factory AutoTransferTarget.friend(Friend friend) {
    return AutoTransferTarget._(
      kind: AutoTransferTargetKind.friend,
      friend: friend,
      recipientUid: friend.friendUserId,
      displayName: friend.friendDisplayName.isNotEmpty
          ? friend.friendDisplayName
          : friend.friendEmail,
    );
  }

  factory AutoTransferTarget.nearbyPeer(
    LocalNearbyPeer peer, {
    DeviceModel? device,
    Friend? friend,
  }) {
    if ((device != null && device.id != peer.deviceId) ||
        (friend != null && friend.friendUserId != peer.uid)) {
      throw ArgumentError('Nearby fallback identity does not match the peer.');
    }
    return AutoTransferTarget._(
      kind: AutoTransferTargetKind.nearbyPeer,
      nearbyPeer: peer,
      device: device,
      friend: friend,
      recipientUid: peer.uid,
      recipientDeviceId: peer.deviceId,
      displayName: peer.displayName,
    );
  }

  final AutoTransferTargetKind kind;
  final DeviceModel? device;
  final Friend? friend;
  final LocalNearbyPeer? nearbyPeer;
  final String? recipientUid;
  final String? recipientDeviceId;
  final String displayName;

  String cacheKey({String? networkHint}) {
    return [
      kind.name,
      recipientUid ?? 'unknown-user',
      recipientDeviceId ?? 'unknown-device',
      networkHint ?? 'unknown-network',
    ].join('|');
  }
}

class AutoTransferJob {
  const AutoTransferJob({
    required this.target,
    required this.files,
    this.mode = TransferSendMode.auto,
  });

  final AutoTransferTarget target;
  final List<ShareableFile> files;
  final TransferSendMode mode;
}

class TransportProbeResult {
  const TransportProbeResult({
    required this.transportId,
    required this.available,
    required this.routeKind,
    required this.connectionSubtype,
    required this.score,
    this.failureReason,
    this.detail,
    this.metadata,
  });

  factory TransportProbeResult.available({
    required String transportId,
    required String routeKind,
    required String connectionSubtype,
    required double score,
    Object? metadata,
    String? detail,
  }) {
    return TransportProbeResult(
      transportId: transportId,
      available: true,
      routeKind: routeKind,
      connectionSubtype: connectionSubtype,
      score: score,
      metadata: metadata,
      detail: detail,
    );
  }

  factory TransportProbeResult.unavailable({
    required String transportId,
    required String routeKind,
    required String connectionSubtype,
    TransportFailureReason failureReason = TransportFailureReason.unavailable,
    String? detail,
  }) {
    return TransportProbeResult(
      transportId: transportId,
      available: false,
      routeKind: routeKind,
      connectionSubtype: connectionSubtype,
      score: 0,
      failureReason: failureReason,
      detail: detail,
    );
  }

  final String transportId;
  final bool available;
  final String routeKind;
  final String connectionSubtype;
  final double score;
  final TransportFailureReason? failureReason;
  final String? detail;
  final Object? metadata;
}

class TransferExecutionResult {
  const TransferExecutionResult({
    required this.transportId,
    required this.started,
    required this.routeKind,
    required this.connectionSubtype,
    required this.localLane,
    this.detail,
    this.terminalFailure = false,
  });

  final String transportId;
  final bool started;
  final String routeKind;
  final String connectionSubtype;
  final bool localLane;
  final String? detail;

  /// The route failed after it began handling the file; do not resend it.
  final bool terminalFailure;
}

class AutoTransferAttempt {
  const AutoTransferAttempt({
    required this.transportId,
    required this.available,
    this.failureReason,
    this.detail,
  });

  final String transportId;
  final bool available;
  final TransportFailureReason? failureReason;
  final String? detail;
}

class AutoTransferResult {
  const AutoTransferResult({
    required this.execution,
    required this.attempts,
    this.diagnostics,
  });

  final TransferExecutionResult execution;
  final List<AutoTransferAttempt> attempts;
  final AutoTransferDecisionDiagnostics? diagnostics;

  bool get localLane => execution.localLane;
}

class AutoTransferCandidateDiagnostics {
  const AutoTransferCandidateDiagnostics({
    required this.transportId,
    required this.routeKind,
    required this.connectionSubtype,
    required this.available,
    required this.baseScore,
    required this.qualityAdjustment,
    required this.finalScore,
    this.failureReason,
    this.detail,
  });

  final String transportId;
  final String routeKind;
  final String connectionSubtype;
  final bool available;
  final double baseScore;
  final double qualityAdjustment;
  final double finalScore;
  final TransportFailureReason? failureReason;
  final String? detail;
}

class AutoTransferDecisionDiagnostics {
  const AutoTransferDecisionDiagnostics({
    required this.recordedAt,
    required this.targetKind,
    required this.targetToken,
    required this.networkHint,
    required this.selectedTransportId,
    required this.candidates,
  });

  final DateTime recordedAt;
  final AutoTransferTargetKind targetKind;
  final String targetToken;
  final String? networkHint;
  final String? selectedTransportId;
  final List<AutoTransferCandidateDiagnostics> candidates;
}

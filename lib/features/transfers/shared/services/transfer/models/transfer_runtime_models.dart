import 'package:zap/features/transfers/shared/services/transfer/workflow/transfer_workflow_models.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';

export 'package:zap/features/transfers/shared/services/transfer/workflow/transfer_workflow_models.dart';

class TransferProgressStatus {
  static const String transferring = 'transferring';
  static const String done = 'done';
  static const String cancelled = 'cancelled';
  static const String pending = 'pending';
  static const String failed = 'failed';
}

class TransferAuthorizationMode {
  static const String unknown = 'unknown';
  static const String self = 'self';
  static const String friends = 'friends';
  static const String nearby = 'nearby';
}

class TransferRuntimeStage {
  static const String pending = 'pending';
  static const String accepted = 'accepted';
  static const String connecting = 'connecting';
  static const String transferring = 'transferring';
  static const String finalizing = 'finalizing';
  static const String completed = 'completed';
  static const String cancelled = 'cancelled';
  static const String failed = 'failed';
}

class TransferIdentityVerificationState {
  static const String unknown = 'unknown';
  static const String notApplicable = 'not_applicable';
  static const String pending = 'pending';
  static const String verified = 'verified';
  static const String unverified = 'unverified';
  static const String mismatch = 'mismatch';
}

class TransferEncryptionMode {
  static const String unknown = 'unknown';
  static const String transportOnly = 'transport_only';
  static const String appLayer = 'app_layer';
}

class TransferTuningProfile {
  static const String unknown = 'unknown';
  static const String lanSocket = 'lan_socket';
  static const String nearbyNative = 'nearby_native';
  static const String nearbyCompat = 'nearby_compat';
  static const String webrtcDirect = 'webrtc_direct';
  static const String webrtcRelay = 'webrtc_relay';
}

class TransferRuntimeEndpointState {
  static const String pending = 'pending';
  static const String accepted = 'accepted';
  static const String connecting = 'connecting';
  static const String transferring = 'transferring';
  static const String finalizing = 'finalizing';
  static const String completed = 'completed';
  static const String cancelled = 'cancelled';
  static const String failed = 'failed';
}

class TransferRouteKind {
  static const String unknown = 'unknown';
  static const String lan = 'lan';
  static const String nearby = 'nearby';
  static const String remote = 'remote';
}

class TransferConnectionSubtype {
  static const String unknown = 'unknown';
  static const String lanSocket = 'lan_socket';
  static const String nearbyNative = 'nearby_native';
  static const String nearbyCompat = 'nearby_compat';
  static const String webrtcDirect = 'webrtc_direct';
  static const String webrtcRelay = 'webrtc_relay';
}

class TransferProgressNode {
  final String fileName;
  final int fileSize;
  final String recipientUid;
  final double progress;
  final String status;
  final int? startedAt;
  final String routeKind;
  final String connectionSubtype;
  final bool fallbackUsed;
  final int? setupLatencyMs;
  final int? routePlanLatencyMs;
  final int? handshakeLatencyMs;
  final int? transferStartLatencyMs;
  final double? averageThroughputKbps;
  final double? peakThroughputKbps;
  final int? retryCount;
  final int? chunkSizeBytes;
  final int? pacingDelayMs;
  final String authorizationMode;
  final String identityVerificationState;
  final String encryptionMode;
  final String tuningProfile;
  final String? verificationDetail;

  const TransferProgressNode({
    required this.fileName,
    required this.fileSize,
    required this.recipientUid,
    required this.progress,
    required this.status,
    this.startedAt,
    this.routeKind = TransferRouteKind.unknown,
    this.connectionSubtype = TransferConnectionSubtype.unknown,
    this.fallbackUsed = false,
    this.setupLatencyMs,
    this.routePlanLatencyMs,
    this.handshakeLatencyMs,
    this.transferStartLatencyMs,
    this.averageThroughputKbps,
    this.peakThroughputKbps,
    this.retryCount,
    this.chunkSizeBytes,
    this.pacingDelayMs,
    this.authorizationMode = TransferAuthorizationMode.unknown,
    this.identityVerificationState = TransferIdentityVerificationState.unknown,
    this.encryptionMode = TransferEncryptionMode.unknown,
    this.tuningProfile = TransferTuningProfile.unknown,
    this.verificationDetail,
  });

  factory TransferProgressNode.fromMap(Map<dynamic, dynamic> raw) {
    final data = Map<String, dynamic>.from(raw);
    return TransferProgressNode(
      fileName: data['fileName'] as String? ?? '',
      fileSize: (data['fileSize'] as num?)?.toInt() ?? 0,
      recipientUid: data['recipientUid'] as String? ?? '',
      progress: (data['progress'] as num?)?.toDouble() ?? 0.0,
      status: data['status'] as String? ?? TransferProgressStatus.transferring,
      startedAt: (data['startedAt'] as num?)?.toInt(),
      routeKind: data['routeKind'] as String? ?? TransferRouteKind.unknown,
      connectionSubtype: data['connectionSubtype'] as String? ??
          TransferConnectionSubtype.unknown,
      fallbackUsed: data['fallbackUsed'] == true,
      setupLatencyMs: (data['setupLatencyMs'] as num?)?.toInt(),
      routePlanLatencyMs: (data['routePlanLatencyMs'] as num?)?.toInt(),
      handshakeLatencyMs: (data['handshakeLatencyMs'] as num?)?.toInt(),
      transferStartLatencyMs: (data['transferStartLatencyMs'] as num?)?.toInt(),
      averageThroughputKbps:
          (data['averageThroughputKbps'] as num?)?.toDouble(),
      peakThroughputKbps: (data['peakThroughputKbps'] as num?)?.toDouble(),
      retryCount: (data['retryCount'] as num?)?.toInt(),
      chunkSizeBytes: (data['chunkSizeBytes'] as num?)?.toInt(),
      pacingDelayMs: (data['pacingDelayMs'] as num?)?.toInt(),
      authorizationMode: data['authorizationMode'] as String? ??
          TransferAuthorizationMode.unknown,
      identityVerificationState: data['identityVerificationState'] as String? ??
          TransferIdentityVerificationState.unknown,
      encryptionMode:
          data['encryptionMode'] as String? ?? TransferEncryptionMode.unknown,
      tuningProfile:
          data['tuningProfile'] as String? ?? TransferTuningProfile.unknown,
      verificationDetail: data['verificationDetail'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fileName': fileName,
      'fileSize': fileSize,
      'recipientUid': recipientUid,
      'progress': progress,
      'status': status,
      if (startedAt != null) 'startedAt': startedAt,
      'routeKind': routeKind,
      'connectionSubtype': connectionSubtype,
      'fallbackUsed': fallbackUsed,
      if (setupLatencyMs != null) 'setupLatencyMs': setupLatencyMs,
      if (routePlanLatencyMs != null) 'routePlanLatencyMs': routePlanLatencyMs,
      if (handshakeLatencyMs != null) 'handshakeLatencyMs': handshakeLatencyMs,
      if (transferStartLatencyMs != null)
        'transferStartLatencyMs': transferStartLatencyMs,
      if (averageThroughputKbps != null)
        'averageThroughputKbps': averageThroughputKbps,
      if (peakThroughputKbps != null) 'peakThroughputKbps': peakThroughputKbps,
      if (retryCount != null) 'retryCount': retryCount,
      if (chunkSizeBytes != null) 'chunkSizeBytes': chunkSizeBytes,
      if (pacingDelayMs != null) 'pacingDelayMs': pacingDelayMs,
      'authorizationMode': authorizationMode,
      'identityVerificationState': identityVerificationState,
      'encryptionMode': encryptionMode,
      'tuningProfile': tuningProfile,
      if (verificationDetail != null) 'verificationDetail': verificationDetail,
    };
  }

  TransferWorkflowStatus? get statusValue =>
      TransferWorkflowStatusCodec.fromWireName(status);
}

class TransferRuntimeSnapshot {
  final String fileName;
  final int fileSize;
  final String recipientUid;
  final double progress;
  final String status;
  final String stage;
  final int? startedAt;
  final int? updatedAt;
  final int bytesTransferred;
  final int totalBytes;
  final String senderState;
  final String receiverState;
  final int? completedAt;
  final String? cancelledBy;
  final String? failureReason;
  final String? completionReason;
  final String? terminalDetail;
  final String routeKind;
  final String connectionSubtype;
  final bool fallbackUsed;
  final List<String> fallbackChain;
  final int? setupLatencyMs;
  final int? routePlanLatencyMs;
  final int? handshakeLatencyMs;
  final int? transferStartLatencyMs;
  final double? averageThroughputKbps;
  final double? peakThroughputKbps;
  final int? retryCount;
  final int? chunkSizeBytes;
  final int? pacingDelayMs;
  final String authorizationMode;
  final String identityVerificationState;
  final String encryptionMode;
  final String tuningProfile;
  final String? verificationDetail;

  const TransferRuntimeSnapshot({
    required this.fileName,
    required this.fileSize,
    required this.recipientUid,
    required this.progress,
    required this.status,
    required this.stage,
    required this.startedAt,
    required this.updatedAt,
    required this.bytesTransferred,
    required this.totalBytes,
    required this.senderState,
    required this.receiverState,
    this.completedAt,
    this.cancelledBy,
    this.failureReason,
    this.completionReason,
    this.terminalDetail,
    this.routeKind = TransferRouteKind.unknown,
    this.connectionSubtype = TransferConnectionSubtype.unknown,
    this.fallbackUsed = false,
    this.fallbackChain = const <String>[],
    this.setupLatencyMs,
    this.routePlanLatencyMs,
    this.handshakeLatencyMs,
    this.transferStartLatencyMs,
    this.averageThroughputKbps,
    this.peakThroughputKbps,
    this.retryCount,
    this.chunkSizeBytes,
    this.pacingDelayMs,
    this.authorizationMode = TransferAuthorizationMode.unknown,
    this.identityVerificationState = TransferIdentityVerificationState.unknown,
    this.encryptionMode = TransferEncryptionMode.unknown,
    this.tuningProfile = TransferTuningProfile.unknown,
    this.verificationDetail,
  });

  factory TransferRuntimeSnapshot.fromMap(Map<dynamic, dynamic> raw) {
    final data = Map<String, dynamic>.from(raw);
    final fileSize = (data['fileSize'] as num?)?.toInt() ?? 0;
    final totalBytes = (data['totalBytes'] as num?)?.toInt() ?? fileSize;
    return TransferRuntimeSnapshot(
      fileName: data['fileName'] as String? ?? '',
      fileSize: fileSize,
      recipientUid: data['recipientUid'] as String? ?? '',
      progress: (data['progress'] as num?)?.toDouble() ?? 0.0,
      status: data['status'] as String? ?? TransferProgressStatus.pending,
      stage: data['stage'] as String? ?? TransferRuntimeStage.pending,
      startedAt: (data['startedAt'] as num?)?.toInt(),
      updatedAt: (data['updatedAt'] as num?)?.toInt(),
      bytesTransferred: (data['bytesTransferred'] as num?)?.toInt() ?? 0,
      totalBytes: totalBytes,
      senderState: data['senderState'] as String? ??
          TransferRuntimeEndpointState.pending,
      receiverState: data['receiverState'] as String? ??
          TransferRuntimeEndpointState.pending,
      completedAt: (data['completedAt'] as num?)?.toInt(),
      cancelledBy: data['cancelledBy'] as String?,
      failureReason: data['failureReason'] as String?,
      completionReason: data['completionReason'] as String?,
      terminalDetail: data['terminalDetail'] as String?,
      routeKind: data['routeKind'] as String? ?? TransferRouteKind.unknown,
      connectionSubtype: data['connectionSubtype'] as String? ??
          TransferConnectionSubtype.unknown,
      fallbackUsed: data['fallbackUsed'] == true,
      fallbackChain: ((data['fallbackChain'] as List?) ?? const <dynamic>[])
          .whereType<String>()
          .toList(growable: false),
      setupLatencyMs: (data['setupLatencyMs'] as num?)?.toInt(),
      routePlanLatencyMs: (data['routePlanLatencyMs'] as num?)?.toInt(),
      handshakeLatencyMs: (data['handshakeLatencyMs'] as num?)?.toInt(),
      transferStartLatencyMs: (data['transferStartLatencyMs'] as num?)?.toInt(),
      averageThroughputKbps:
          (data['averageThroughputKbps'] as num?)?.toDouble(),
      peakThroughputKbps: (data['peakThroughputKbps'] as num?)?.toDouble(),
      retryCount: (data['retryCount'] as num?)?.toInt(),
      chunkSizeBytes: (data['chunkSizeBytes'] as num?)?.toInt(),
      pacingDelayMs: (data['pacingDelayMs'] as num?)?.toInt(),
      authorizationMode: data['authorizationMode'] as String? ??
          TransferAuthorizationMode.unknown,
      identityVerificationState: data['identityVerificationState'] as String? ??
          TransferIdentityVerificationState.unknown,
      encryptionMode:
          data['encryptionMode'] as String? ?? TransferEncryptionMode.unknown,
      tuningProfile:
          data['tuningProfile'] as String? ?? TransferTuningProfile.unknown,
      verificationDetail: data['verificationDetail'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fileName': fileName,
      'fileSize': fileSize,
      'recipientUid': recipientUid,
      'progress': progress,
      'status': status,
      'stage': stage,
      if (startedAt != null) 'startedAt': startedAt,
      if (updatedAt != null) 'updatedAt': updatedAt,
      'bytesTransferred': bytesTransferred,
      'totalBytes': totalBytes,
      'senderState': senderState,
      'receiverState': receiverState,
      if (completedAt != null) 'completedAt': completedAt,
      if (cancelledBy != null) 'cancelledBy': cancelledBy,
      if (failureReason != null) 'failureReason': failureReason,
      if (completionReason != null) 'completionReason': completionReason,
      if (terminalDetail != null) 'terminalDetail': terminalDetail,
      'routeKind': routeKind,
      'connectionSubtype': connectionSubtype,
      'fallbackUsed': fallbackUsed,
      if (fallbackChain.isNotEmpty) 'fallbackChain': fallbackChain,
      if (setupLatencyMs != null) 'setupLatencyMs': setupLatencyMs,
      if (routePlanLatencyMs != null) 'routePlanLatencyMs': routePlanLatencyMs,
      if (handshakeLatencyMs != null) 'handshakeLatencyMs': handshakeLatencyMs,
      if (transferStartLatencyMs != null)
        'transferStartLatencyMs': transferStartLatencyMs,
      if (averageThroughputKbps != null)
        'averageThroughputKbps': averageThroughputKbps,
      if (peakThroughputKbps != null) 'peakThroughputKbps': peakThroughputKbps,
      if (retryCount != null) 'retryCount': retryCount,
      if (chunkSizeBytes != null) 'chunkSizeBytes': chunkSizeBytes,
      if (pacingDelayMs != null) 'pacingDelayMs': pacingDelayMs,
      'authorizationMode': authorizationMode,
      'identityVerificationState': identityVerificationState,
      'encryptionMode': encryptionMode,
      'tuningProfile': tuningProfile,
      if (verificationDetail != null) 'verificationDetail': verificationDetail,
    };
  }

  TransferRuntimeSnapshot copyWith({
    String? fileName,
    int? fileSize,
    String? recipientUid,
    double? progress,
    String? status,
    String? stage,
    int? startedAt,
    int? updatedAt,
    int? bytesTransferred,
    int? totalBytes,
    String? senderState,
    String? receiverState,
    int? completedAt,
    String? cancelledBy,
    String? failureReason,
    String? completionReason,
    String? terminalDetail,
    String? routeKind,
    String? connectionSubtype,
    bool? fallbackUsed,
    List<String>? fallbackChain,
    int? setupLatencyMs,
    int? routePlanLatencyMs,
    int? handshakeLatencyMs,
    int? transferStartLatencyMs,
    double? averageThroughputKbps,
    double? peakThroughputKbps,
    int? retryCount,
    int? chunkSizeBytes,
    int? pacingDelayMs,
    String? authorizationMode,
    String? identityVerificationState,
    String? encryptionMode,
    String? tuningProfile,
    String? verificationDetail,
  }) {
    return TransferRuntimeSnapshot(
      fileName: fileName ?? this.fileName,
      fileSize: fileSize ?? this.fileSize,
      recipientUid: recipientUid ?? this.recipientUid,
      progress: progress ?? this.progress,
      status: status ?? this.status,
      stage: stage ?? this.stage,
      startedAt: startedAt ?? this.startedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      bytesTransferred: bytesTransferred ?? this.bytesTransferred,
      totalBytes: totalBytes ?? this.totalBytes,
      senderState: senderState ?? this.senderState,
      receiverState: receiverState ?? this.receiverState,
      completedAt: completedAt ?? this.completedAt,
      cancelledBy: cancelledBy ?? this.cancelledBy,
      failureReason: failureReason ?? this.failureReason,
      completionReason: completionReason ?? this.completionReason,
      terminalDetail: terminalDetail ?? this.terminalDetail,
      routeKind: routeKind ?? this.routeKind,
      connectionSubtype: connectionSubtype ?? this.connectionSubtype,
      fallbackUsed: fallbackUsed ?? this.fallbackUsed,
      fallbackChain: fallbackChain ?? this.fallbackChain,
      setupLatencyMs: setupLatencyMs ?? this.setupLatencyMs,
      routePlanLatencyMs: routePlanLatencyMs ?? this.routePlanLatencyMs,
      handshakeLatencyMs: handshakeLatencyMs ?? this.handshakeLatencyMs,
      transferStartLatencyMs:
          transferStartLatencyMs ?? this.transferStartLatencyMs,
      averageThroughputKbps:
          averageThroughputKbps ?? this.averageThroughputKbps,
      peakThroughputKbps: peakThroughputKbps ?? this.peakThroughputKbps,
      retryCount: retryCount ?? this.retryCount,
      chunkSizeBytes: chunkSizeBytes ?? this.chunkSizeBytes,
      pacingDelayMs: pacingDelayMs ?? this.pacingDelayMs,
      authorizationMode: authorizationMode ?? this.authorizationMode,
      identityVerificationState:
          identityVerificationState ?? this.identityVerificationState,
      encryptionMode: encryptionMode ?? this.encryptionMode,
      tuningProfile: tuningProfile ?? this.tuningProfile,
      verificationDetail: verificationDetail ?? this.verificationDetail,
    );
  }

  TransferProgressNode toProgressNode() {
    return TransferProgressNode(
      fileName: fileName,
      fileSize: fileSize,
      recipientUid: recipientUid,
      progress: progress,
      status: status,
      startedAt: startedAt,
      routeKind: routeKind,
      connectionSubtype: connectionSubtype,
      fallbackUsed: fallbackUsed,
      setupLatencyMs: setupLatencyMs,
      routePlanLatencyMs: routePlanLatencyMs,
      handshakeLatencyMs: handshakeLatencyMs,
      transferStartLatencyMs: transferStartLatencyMs,
      averageThroughputKbps: averageThroughputKbps,
      peakThroughputKbps: peakThroughputKbps,
      retryCount: retryCount,
      chunkSizeBytes: chunkSizeBytes,
      pacingDelayMs: pacingDelayMs,
      authorizationMode: authorizationMode,
      identityVerificationState: identityVerificationState,
      encryptionMode: encryptionMode,
      tuningProfile: tuningProfile,
      verificationDetail: verificationDetail,
    );
  }
}

String transferRuntimeStatusLabel(TransferRuntimeSnapshot snapshot) {
  final routeLabel = transferConnectionSubtypeLabel(snapshot.connectionSubtype);
  switch (snapshot.stage) {
    case TransferRuntimeStage.pending:
      return 'Waiting for acceptance...';
    case TransferRuntimeStage.accepted:
      return 'Accepted';
    case TransferRuntimeStage.connecting:
      return routeLabel == null
          ? 'Connecting...'
          : 'Connecting via $routeLabel...';
    case TransferRuntimeStage.transferring:
      return routeLabel == null
          ? 'Transferring...'
          : 'Transferring via $routeLabel...';
    case TransferRuntimeStage.finalizing:
      return 'Finalizing...';
    case TransferRuntimeStage.completed:
      if (snapshot.completionReason == 'skipped') {
        return 'Skipped existing file';
      }
      return 'Completed';
    case TransferRuntimeStage.cancelled:
      return 'Cancelled';
    case TransferRuntimeStage.failed:
      return snapshot.failureReason?.isNotEmpty == true
          ? snapshot.failureReason!
          : 'Failed';
  }
  return 'Preparing...';
}

String? transferConnectionSubtypeLabel(String subtype) {
  switch (subtype) {
    case TransferConnectionSubtype.lanSocket:
      return 'LAN';
    case TransferConnectionSubtype.nearbyNative:
      return 'Nearby';
    case TransferConnectionSubtype.nearbyCompat:
      return 'Nearby';
    case TransferConnectionSubtype.webrtcDirect:
      return 'Direct';
    case TransferConnectionSubtype.webrtcRelay:
      return 'Relay';
    default:
      return null;
  }
}

TransferUiPhase transferRuntimeUiPhase(TransferRuntimeSnapshot snapshot) {
  switch (snapshot.stage) {
    case TransferRuntimeStage.pending:
    case TransferRuntimeStage.accepted:
      return TransferUiPhase.waiting;
    case TransferRuntimeStage.connecting:
      return TransferUiPhase.preparing;
    case TransferRuntimeStage.transferring:
      return TransferUiPhase.transferring;
    case TransferRuntimeStage.finalizing:
      return TransferUiPhase.verifying;
    case TransferRuntimeStage.completed:
      return TransferUiPhase.completed;
    case TransferRuntimeStage.cancelled:
      return TransferUiPhase.cancelled;
    case TransferRuntimeStage.failed:
      return TransferUiPhase.failed;
  }
  return TransferUiPhase.preparing;
}

class TransferSessionRecord {
  final String recipientUid;
  final String recipientDeviceId;
  final String senderDeviceId;
  final int createdAt;
  final int expiresAt;
  final String status;
  final String authorizationMode;
  final String? networkHintHash;

  const TransferSessionRecord({
    required this.recipientUid,
    required this.recipientDeviceId,
    required this.senderDeviceId,
    required this.createdAt,
    required this.expiresAt,
    required this.status,
    this.authorizationMode = TransferAuthorizationMode.unknown,
    this.networkHintHash,
  });

  factory TransferSessionRecord.fromMap(Map<dynamic, dynamic> raw) {
    final data = Map<String, dynamic>.from(raw);
    return TransferSessionRecord(
      recipientUid: data['recipientUid'] as String? ?? '',
      recipientDeviceId: data['recipientDeviceId'] as String? ?? '',
      senderDeviceId: data['senderDeviceId'] as String? ?? '',
      createdAt: (data['createdAt'] as num?)?.toInt() ?? 0,
      expiresAt: (data['expiresAt'] as num?)?.toInt() ?? 0,
      status: data['status'] as String? ?? TransferProgressStatus.pending,
      authorizationMode: data['authorizationMode'] as String? ??
          TransferAuthorizationMode.unknown,
      networkHintHash: data['networkHintHash'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'recipientUid': recipientUid,
      'recipientDeviceId': recipientDeviceId,
      'senderDeviceId': senderDeviceId,
      'createdAt': createdAt,
      'expiresAt': expiresAt,
      'status': status,
      'authorizationMode': authorizationMode,
      if (networkHintHash != null) 'networkHintHash': networkHintHash,
    };
  }

  TransferWorkflowStatus? get statusValue =>
      TransferWorkflowStatusCodec.fromWireName(status);

  TransferAuthorizationModeValue get authorizationModeValue =>
      TransferAuthorizationModeValueCodec.fromWireName(authorizationMode);
}

class TransferSessionCreateResult {
  final String transferId;
  final TransferSessionRecord? sessionRecord;

  const TransferSessionCreateResult({
    required this.transferId,
    this.sessionRecord,
  });
}

class TransferTelemetryEvent {
  final String transferId;
  final String step;
  final DateTime timestamp;
  final Map<String, dynamic> data;

  const TransferTelemetryEvent({
    required this.transferId,
    required this.step,
    required this.timestamp,
    this.data = const {},
  });

  Map<String, dynamic> toJson() {
    return {
      'transferId': transferId,
      'step': step,
      'timestamp': timestamp.toIso8601String(),
      ...data,
    };
  }
}

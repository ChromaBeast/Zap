part of 'transfer_runtime_models.dart';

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


part of 'transfer_runtime_models.dart';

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
      stage: data['stage'] as String? ??
          switch (data['status'] as String?) {
            TransferProgressStatus.done => TransferRuntimeStage.finalizing,
            TransferProgressStatus.transferring =>
              TransferRuntimeStage.transferring,
            TransferProgressStatus.cancelled => TransferRuntimeStage.cancelled,
            TransferProgressStatus.failed => TransferRuntimeStage.failed,
            _ => TransferRuntimeStage.pending,
          },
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


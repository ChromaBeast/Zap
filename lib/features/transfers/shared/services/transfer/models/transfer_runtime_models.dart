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

class TransferProgressNode {
  final String fileName;
  final int fileSize;
  final String recipientUid;
  final double progress;
  final String status;
  final int? startedAt;

  const TransferProgressNode({
    required this.fileName,
    required this.fileSize,
    required this.recipientUid,
    required this.progress,
    required this.status,
    this.startedAt,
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
    );
  }
}

String transferRuntimeStatusLabel(TransferRuntimeSnapshot snapshot) {
  switch (snapshot.stage) {
    case TransferRuntimeStage.pending:
      return 'Waiting for acceptance...';
    case TransferRuntimeStage.accepted:
      return 'Accepted';
    case TransferRuntimeStage.connecting:
      return 'Connecting...';
    case TransferRuntimeStage.transferring:
      return 'Transferring...';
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

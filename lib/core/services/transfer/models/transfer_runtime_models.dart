class TransferProgressStatus {
  static const String transferring = 'transferring';
  static const String done = 'done';
  static const String cancelled = 'cancelled';
  static const String pending = 'pending';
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
}

class TransferSessionRecord {
  final String recipientUid;
  final String recipientDeviceId;
  final String senderDeviceId;
  final int createdAt;
  final int expiresAt;
  final String status;

  const TransferSessionRecord({
    required this.recipientUid,
    required this.recipientDeviceId,
    required this.senderDeviceId,
    required this.createdAt,
    required this.expiresAt,
    required this.status,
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
    };
  }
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

class IncomingTransferMetadata {
  final String fileName;
  final int size;
  final String? transferId;
  final bool compressed;

  const IncomingTransferMetadata({
    required this.fileName,
    required this.size,
    required this.transferId,
    required this.compressed,
  });

  factory IncomingTransferMetadata.fromMap(Map<String, dynamic> data) {
    return IncomingTransferMetadata(
      fileName: data['name'] as String? ?? '',
      size: (data['size'] as num?)?.toInt() ?? 0,
      transferId: data['id'] as String?,
      compressed: data['compressed'] == true,
    );
  }
}

class IncomingTransferRequest {
  final String fileName;
  final String deviceId;
  final int size;
  final String transferId;
  final String? remoteUserId;

  const IncomingTransferRequest({
    required this.fileName,
    required this.deviceId,
    required this.size,
    required this.transferId,
    required this.remoteUserId,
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

part of 'transfer_runtime_models.dart';

class TransferSessionRecord {
  final String? senderUid;
  final String recipientUid;
  final String recipientDeviceId;
  final String senderDeviceId;
  final int createdAt;
  final int expiresAt;
  final String status;
  final String authorizationMode;
  final String? networkHintHash;
  final String? lanSecret;
  final String? friendRequestId;
  final List<String>? lanAcceptedTransferIds;

  const TransferSessionRecord({
    this.senderUid,
    required this.recipientUid,
    required this.recipientDeviceId,
    required this.senderDeviceId,
    required this.createdAt,
    required this.expiresAt,
    required this.status,
    this.authorizationMode = TransferAuthorizationMode.unknown,
    this.networkHintHash,
    this.lanSecret,
    this.friendRequestId,
    this.lanAcceptedTransferIds,
  });

  factory TransferSessionRecord.fromMap(Map<dynamic, dynamic> raw) {
    final data = Map<String, dynamic>.from(raw);
    return TransferSessionRecord(
      senderUid: data['senderUid'] as String?,
      recipientUid: data['recipientUid'] as String? ?? '',
      recipientDeviceId: data['recipientDeviceId'] as String? ?? '',
      senderDeviceId: data['senderDeviceId'] as String? ?? '',
      createdAt: (data['createdAt'] as num?)?.toInt() ?? 0,
      expiresAt: (data['expiresAt'] as num?)?.toInt() ?? 0,
      status: data['status'] as String? ?? TransferProgressStatus.pending,
      authorizationMode: data['authorizationMode'] as String? ??
          TransferAuthorizationMode.unknown,
      networkHintHash: data['networkHintHash'] as String?,
      lanSecret: data['lanSecret'] as String?,
      friendRequestId: data['friendRequestId'] as String?,
      lanAcceptedTransferIds: (data['lanAcceptedTransferIds'] as List?)
          ?.whereType<String>()
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (senderUid != null) 'senderUid': senderUid,
      'recipientUid': recipientUid,
      'recipientDeviceId': recipientDeviceId,
      'senderDeviceId': senderDeviceId,
      'createdAt': createdAt,
      'expiresAt': expiresAt,
      'status': status,
      'authorizationMode': authorizationMode,
      if (networkHintHash != null) 'networkHintHash': networkHintHash,
      if (lanSecret != null) 'lanSecret': lanSecret,
      if (friendRequestId != null) 'friendRequestId': friendRequestId,
      if (lanAcceptedTransferIds != null)
        'lanAcceptedTransferIds': lanAcceptedTransferIds,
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

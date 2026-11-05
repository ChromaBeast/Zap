part of 'transfer_request_service.dart';

class CreateTransferRequestPayload {
  final String recipientUid;
  final String? senderDeviceId;
  final String? recipientDeviceId;
  final String fileName;
  final int fileSize;
  final String? senderTransferId;
  final List<TransferRequestFile>? files;

  const CreateTransferRequestPayload({
    required this.recipientUid,
    this.senderDeviceId,
    this.recipientDeviceId,
    required this.fileName,
    required this.fileSize,
    this.senderTransferId,
    this.files,
  });

  Map<String, dynamic> toJson() {
    return {
      'recipientUid': recipientUid,
      if (senderDeviceId != null) 'senderDeviceId': senderDeviceId,
      if (recipientDeviceId != null) 'recipientDeviceId': recipientDeviceId,
      'fileName': fileName,
      'fileSize': fileSize,
      if (senderTransferId != null) 'senderTransferId': senderTransferId,
      if (files != null) 'files': files!.map((file) => file.toJson()).toList(),
    };
  }
}

class CreateTransferRequestResult {
  final String requestId;

  /// True when the server already pushed a notification to the recipient.
  /// False for older servers that do not report it, so callers still nudge.
  final bool serverNotified;

  const CreateTransferRequestResult({
    required this.requestId,
    this.serverNotified = false,
  });

  factory CreateTransferRequestResult.fromCallableResult(dynamic raw) {
    final data = raw as Map?;
    final requestId = data?['requestId'] as String?;
    if (requestId == null || requestId.isEmpty) {
      throw Exception('Failed to create transfer request');
    }
    return CreateTransferRequestResult(
      requestId: requestId,
      serverNotified: data?['notified'] == true,
    );
  }
}

class RespondTransferRequestPayload {
  final String requestId;
  final String action;
  final String? acceptedDeviceId;
  final String? recipientUid;
  final List<String>? acceptedSenderTransferIds;

  const RespondTransferRequestPayload({
    required this.requestId,
    required this.action,
    this.acceptedDeviceId,
    this.recipientUid,
    this.acceptedSenderTransferIds,
  });

  Map<String, dynamic> toJson() {
    return {
      'requestId': requestId,
      'action': action,
      if (acceptedDeviceId != null) 'acceptedDeviceId': acceptedDeviceId,
      if (recipientUid != null) 'recipientUid': recipientUid,
      if (acceptedSenderTransferIds != null)
        'acceptedSenderTransferIds': acceptedSenderTransferIds,
    };
  }
}

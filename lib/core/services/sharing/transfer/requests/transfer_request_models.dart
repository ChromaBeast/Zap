part of 'transfer_request_service.dart';

class TransferRequestFile {
  final String fileName;
  final int fileSize;
  final String? senderTransferId;
  final String? relativePath;
  final String? sha256;

  const TransferRequestFile({
    required this.fileName,
    required this.fileSize,
    this.senderTransferId,
    this.relativePath,
    this.sha256,
  });

  factory TransferRequestFile.fromMap(Map<dynamic, dynamic> raw) {
    final data = Map<String, dynamic>.from(raw);
    final fileName = data['fileName'] as String?;
    final fileSize = (data['fileSize'] as num?)?.toInt();
    if (fileName == null || fileName.isEmpty || fileSize == null) {
      throw FormatException('Invalid transfer request file payload');
    }
    return TransferRequestFile(
      fileName: fileName,
      fileSize: fileSize,
      senderTransferId: data['senderTransferId'] as String?,
      relativePath: data['relativePath'] as String?,
      sha256: data['sha256'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fileName': fileName,
      'fileSize': fileSize,
      if (senderTransferId != null) 'senderTransferId': senderTransferId,
      if (relativePath != null) 'relativePath': relativePath,
      if (sha256 != null) 'sha256': sha256,
    };
  }
}

class TransferRequest {
  final String id;
  final TransferRequestStatus status;
  final String? senderId;
  final String? senderName;
  final String? recipientUid;
  final String? fileName;
  final int? fileSize;
  final int? totalSize;
  final int? timestamp;
  final String? senderTransferId;
  final String? acceptedDeviceId;
  final List<String> acceptedSenderTransferIds;
  final List<TransferRequestFile> files;
  final Map<String, dynamic> raw;

  const TransferRequest({
    required this.id,
    required this.status,
    required this.senderId,
    required this.senderName,
    required this.recipientUid,
    required this.fileName,
    required this.fileSize,
    required this.totalSize,
    required this.timestamp,
    required this.senderTransferId,
    required this.acceptedDeviceId,
    required this.acceptedSenderTransferIds,
    required this.files,
    required this.raw,
  });

  bool get isPending => status == TransferRequestStatus.pending;

  factory TransferRequest.fromMap(String id, Map<dynamic, dynamic> raw) {
    final data = Map<String, dynamic>.from(raw);
    return TransferRequest(
      id: id,
      status: _statusFromRaw(data['status']),
      senderId: data['senderId'] as String?,
      senderName: data['senderName'] as String?,
      recipientUid: data['recipientUid'] as String?,
      fileName: data['fileName'] as String?,
      fileSize: (data['fileSize'] as num?)?.toInt(),
      totalSize: (data['totalSize'] as num?)?.toInt(),
      timestamp: (data['timestamp'] as num?)?.toInt(),
      senderTransferId: data['senderTransferId'] as String?,
      acceptedDeviceId: data['acceptedDeviceId'] as String?,
      acceptedSenderTransferIds:
          _stringListFromRaw(data['acceptedSenderTransferIds']),
      files: _filesFromRaw(data['files']),
      raw: data,
    );
  }

  static List<TransferRequestFile> _filesFromRaw(dynamic raw) {
    if (raw == null) return const [];
    final values = raw is List
        ? raw
        : raw is Map
            ? raw.values.toList()
            : const [];
    final files = <TransferRequestFile>[];
    for (final item in values) {
      if (item is Map) {
        try {
          files.add(TransferRequestFile.fromMap(item));
        } catch (_) {
          // Skip malformed file entries instead of failing the whole request.
        }
      }
    }
    return files;
  }

  static TransferRequestStatus _statusFromRaw(dynamic value) {
    switch ((value as String?)?.toLowerCase()) {
      case 'accepted':
        return TransferRequestStatus.accepted;
      case 'rejected':
        return TransferRequestStatus.rejected;
      case 'cancelled':
        return TransferRequestStatus.cancelled;
      case 'expired':
        return TransferRequestStatus.expired;
      case 'pending':
      default:
        return TransferRequestStatus.pending;
    }
  }

  static List<String> _stringListFromRaw(dynamic raw) {
    if (raw is! List) return const [];
    return raw.whereType<String>().where((item) => item.isNotEmpty).toList();
  }
}

class CreateTransferRequestPayload {
  final String recipientUid;
  final String fileName;
  final int fileSize;
  final String? senderTransferId;
  final List<TransferRequestFile>? files;

  const CreateTransferRequestPayload({
    required this.recipientUid,
    required this.fileName,
    required this.fileSize,
    this.senderTransferId,
    this.files,
  });

  Map<String, dynamic> toJson() {
    return {
      'recipientUid': recipientUid,
      'fileName': fileName,
      'fileSize': fileSize,
      if (senderTransferId != null) 'senderTransferId': senderTransferId,
      if (files != null) 'files': files!.map((file) => file.toJson()).toList(),
    };
  }
}

class CreateTransferRequestResult {
  final String requestId;

  const CreateTransferRequestResult({
    required this.requestId,
  });

  factory CreateTransferRequestResult.fromCallableResult(dynamic raw) {
    final data = raw as Map?;
    final requestId = data?['requestId'] as String?;
    if (requestId == null || requestId.isEmpty) {
      throw Exception('Failed to create transfer request');
    }
    return CreateTransferRequestResult(requestId: requestId);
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

import 'dart:convert';

class NotificationPayloadParseException implements Exception {
  final String message;

  NotificationPayloadParseException(this.message);

  @override
  String toString() => 'NotificationPayloadParseException: $message';
}

abstract class NotificationPayload {
  final String type;

  const NotificationPayload(this.type);

  Map<String, dynamic> toJson();

  String toJsonString() => jsonEncode(toJson());

  static NotificationPayload? tryParse(dynamic raw) {
    if (raw == null) return null;

    try {
      if (raw is String) {
        final decoded = jsonDecode(raw);
        if (decoded is! Map) {
          throw NotificationPayloadParseException(
              'Notification payload string did not decode to a map');
        }
        return fromMap(Map<String, dynamic>.from(decoded));
      }

      if (raw is Map) {
        return fromMap(Map<String, dynamic>.from(raw));
      }

      throw NotificationPayloadParseException(
          'Unsupported notification payload type: ${raw.runtimeType}');
    } catch (e) {
      throw NotificationPayloadParseException(e.toString());
    }
  }

  static NotificationPayload fromMap(Map<String, dynamic> data) {
    final type = data['type'] as String?;
    switch (type) {
      case TransferRequestNotificationPayload.typeValue:
        return TransferRequestNotificationPayload.fromMap(data);
      case TransferActivityNotificationPayload.typeValue:
        return TransferActivityNotificationPayload.fromMap(data);
      default:
        return UnknownNotificationPayload(data);
    }
  }
}

enum TransferActivityNotificationKind {
  started,
  progress,
  complete,
}

extension TransferActivityNotificationKindX
    on TransferActivityNotificationKind {
  String get wireValue => name;

  bool get opensHistory => this == TransferActivityNotificationKind.complete;
}

TransferActivityNotificationKind _transferActivityKindFromWireValue(
  String? value,
) {
  return TransferActivityNotificationKind.values.firstWhere(
    (kind) => kind.wireValue == value,
    orElse: () => TransferActivityNotificationKind.progress,
  );
}

class TransferRequestNotificationPayload extends NotificationPayload {
  static const String typeValue = 'transfer_request';

  final String? requestId;
  final String? senderId;
  final String? senderDeviceId;
  final String senderName;
  final String filename;
  final String? recipientUid;
  final String? recipientDeviceId;
  final int? fileCount;
  final int? totalSize;

  const TransferRequestNotificationPayload({
    this.requestId,
    this.senderId,
    this.senderDeviceId,
    required this.senderName,
    required this.filename,
    this.recipientUid,
    this.recipientDeviceId,
    this.fileCount,
    this.totalSize,
  }) : super(typeValue);

  factory TransferRequestNotificationPayload.fromMap(
      Map<String, dynamic> data) {
    return TransferRequestNotificationPayload(
      requestId: data['requestId'] as String?,
      senderId: data['senderId'] as String?,
      senderDeviceId: data['senderDeviceId'] as String?,
      senderName: data['senderName'] as String? ?? 'Someone',
      filename: data['filename'] as String? ?? 'a file',
      recipientUid: data['recipientUid'] as String?,
      recipientDeviceId: data['recipientDeviceId'] as String?,
      // Push data values are strings; notifications Zap posts keep numbers.
      fileCount: _readInt(data['fileCount']),
      totalSize: _readInt(data['totalSize']),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': type,
      if (requestId != null) 'requestId': requestId,
      if (senderId != null) 'senderId': senderId,
      if (senderDeviceId != null) 'senderDeviceId': senderDeviceId,
      'senderName': senderName,
      'filename': filename,
      if (recipientUid != null) 'recipientUid': recipientUid,
      if (recipientDeviceId != null) 'recipientDeviceId': recipientDeviceId,
      if (fileCount != null) 'fileCount': fileCount,
      if (totalSize != null) 'totalSize': totalSize,
    };
  }
}

class TransferActivityNotificationPayload extends NotificationPayload {
  static const String typeValue = 'transfer_activity';

  final String transferId;
  final String fileName;
  final bool isDownload;
  final TransferActivityNotificationKind kind;
  final int? preferredTabIndex;
  final String? peerUserId;
  final String? peerDeviceId;

  const TransferActivityNotificationPayload({
    required this.transferId,
    required this.fileName,
    required this.isDownload,
    required this.kind,
    this.preferredTabIndex,
    this.peerUserId,
    this.peerDeviceId,
  }) : super(typeValue);

  factory TransferActivityNotificationPayload.fromTransfer({
    required String transferId,
    required String fileName,
    required bool isDownload,
    required TransferActivityNotificationKind kind,
    int? preferredTabIndex,
    String? peerUserId,
    String? peerDeviceId,
  }) {
    return TransferActivityNotificationPayload(
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      kind: kind,
      preferredTabIndex: preferredTabIndex ?? (kind.opensHistory ? 2 : 0),
      peerUserId: peerUserId,
      peerDeviceId: peerDeviceId,
    );
  }

  factory TransferActivityNotificationPayload.fromMap(
    Map<String, dynamic> data,
  ) {
    final kind = _transferActivityKindFromWireValue(data['kind'] as String?);
    return TransferActivityNotificationPayload(
      transferId: data['transferId'] as String? ?? '',
      fileName: data['fileName'] as String? ?? 'a file',
      isDownload: data['isDownload'] as bool? ?? false,
      kind: kind,
      preferredTabIndex:
          _readInt(data['preferredTabIndex'] ?? data['tabIndex']),
      peerUserId: data['peerUserId'] as String?,
      peerDeviceId: data['peerDeviceId'] as String?,
    );
  }

  int get resolvedTabIndex => preferredTabIndex ?? (kind.opensHistory ? 2 : 0);

  bool get isComplete => kind == TransferActivityNotificationKind.complete;

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'transferId': transferId,
      'fileName': fileName,
      'isDownload': isDownload,
      'kind': kind.wireValue,
      if (preferredTabIndex != null) 'preferredTabIndex': preferredTabIndex,
      if (peerUserId != null) 'peerUserId': peerUserId,
      if (peerDeviceId != null) 'peerDeviceId': peerDeviceId,
    };
  }
}

class UnknownNotificationPayload extends NotificationPayload {
  final Map<String, dynamic> raw;

  UnknownNotificationPayload(this.raw)
      : super(raw['type'] as String? ?? 'unknown');

  @override
  Map<String, dynamic> toJson() => Map<String, dynamic>.from(raw);
}

int? _readInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

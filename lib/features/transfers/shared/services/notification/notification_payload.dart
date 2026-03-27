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
      default:
        return UnknownNotificationPayload(data);
    }
  }
}

class TransferRequestNotificationPayload extends NotificationPayload {
  static const String typeValue = 'transfer_request';

  final String? requestId;
  final String? senderId;
  final String senderName;
  final String filename;
  final String? recipientUid;

  const TransferRequestNotificationPayload({
    this.requestId,
    this.senderId,
    required this.senderName,
    required this.filename,
    this.recipientUid,
  }) : super(typeValue);

  factory TransferRequestNotificationPayload.fromMap(
      Map<String, dynamic> data) {
    return TransferRequestNotificationPayload(
      requestId: data['requestId'] as String?,
      senderId: data['senderId'] as String?,
      senderName: data['senderName'] as String? ?? 'Someone',
      filename: data['filename'] as String? ?? 'a file',
      recipientUid: data['recipientUid'] as String?,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': type,
      if (requestId != null) 'requestId': requestId,
      if (senderId != null) 'senderId': senderId,
      'senderName': senderName,
      'filename': filename,
      if (recipientUid != null) 'recipientUid': recipientUid,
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

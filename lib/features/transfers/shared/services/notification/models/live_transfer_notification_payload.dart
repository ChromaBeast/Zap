part of '../notification_service.dart';

/// Strongly typed payload for sending live transfer status updates over MethodChannel.
class LiveTransferNotificationPayload {
  final String transferId;
  final String title;
  final String body;
  final int? progressPercent;
  final bool indeterminate;
  final bool ongoing;
  final String? shortCriticalText;
  final int whenEpochMs;

  const LiveTransferNotificationPayload({
    required this.transferId,
    required this.title,
    required this.body,
    this.progressPercent,
    required this.indeterminate,
    required this.ongoing,
    this.shortCriticalText,
    required this.whenEpochMs,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'transferId': transferId,
      'title': title,
      'body': body,
      'progressPercent': progressPercent,
      'indeterminate': indeterminate,
      'ongoing': ongoing,
      if (shortCriticalText != null) 'shortCriticalText': shortCriticalText,
      'whenEpochMs': whenEpochMs,
    };
  }
}

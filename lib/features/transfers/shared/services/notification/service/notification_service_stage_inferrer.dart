part of '../notification_service.dart';

TransferNotificationStage _inferTransferNotificationStage({
  required String body,
  required bool ongoing,
  required bool indeterminate,
  required bool showCompleteIcon,
  required double? progress,
}) => inferTransferNotificationStage(
  body: body,
  ongoing: ongoing,
  indeterminate: indeterminate,
  showCompleteIcon: showCompleteIcon,
  progress: progress,
);

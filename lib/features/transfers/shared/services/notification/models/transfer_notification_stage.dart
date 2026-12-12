enum TransferNotificationStage {
  request,
  preparing,
  connecting,
  waiting,
  transferring,
  resuming,
  finalizing,
  completed,
  skipped,
  failed,
  cancelled,
  neutral,
}

/// Maps transfer wording and progress to the state rendered by notification
/// surfaces. Kept outside the platform-notification service so the rules are
/// deterministic and directly testable.
TransferNotificationStage inferTransferNotificationStage({
  required String body,
  required bool ongoing,
  required bool indeterminate,
  required bool showCompleteIcon,
  required double? progress,
}) {
  if (showCompleteIcon) return TransferNotificationStage.completed;

  final normalized = body.trim().toLowerCase();
  if (normalized.contains('action needed') ||
      normalized.contains('incoming file request') ||
      normalized.contains('ready to receive')) {
    return TransferNotificationStage.request;
  }
  if (normalized.contains('failed') ||
      normalized.contains('could not') ||
      normalized.contains('error')) {
    return TransferNotificationStage.failed;
  }
  if (normalized.contains('cancel')) return TransferNotificationStage.cancelled;
  if (normalized.contains('skip')) return TransferNotificationStage.skipped;
  if (normalized.contains('finaliz') ||
      normalized.contains('saving') ||
      normalized.contains('save confirmation') ||
      normalized.contains('receiver')) {
    return TransferNotificationStage.finalizing;
  }
  if (normalized.contains('resum')) return TransferNotificationStage.resuming;
  if (normalized.contains('wait') ||
      normalized.contains('approval') ||
      normalized.contains('accept')) {
    return TransferNotificationStage.waiting;
  }
  if (normalized.contains('connect')) {
    return TransferNotificationStage.connecting;
  }
  if (normalized.contains('prepar') ||
      normalized.contains('integrity') ||
      normalized.contains('request')) {
    return TransferNotificationStage.preparing;
  }
  if (normalized.contains('completed') ||
      normalized.contains('saved') ||
      normalized.contains('success')) {
    return TransferNotificationStage.completed;
  }
  if (progress != null && progress > 0) {
    return TransferNotificationStage.transferring;
  }
  if (ongoing || indeterminate) return TransferNotificationStage.preparing;
  return TransferNotificationStage.neutral;
}

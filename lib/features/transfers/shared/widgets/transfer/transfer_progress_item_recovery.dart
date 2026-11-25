part of 'transfer_progress_item.dart';

({
  String? primaryLabel,
  VoidCallback? primaryAction,
  String? secondaryLabel,
  VoidCallback? secondaryAction,
}) _deriveFallbackRecoveryAction(ActiveTransfer transfer) {
  // Producers state the reason; text matching only covers rows without one
  // (e.g. cancelled rows), and only on the untranslated source text.
  final reason = transfer.failureReason ??
      inferTransferFailureReason('${transfer.status} ${transfer.detail ?? ''}');
  final hasPermissionIssue = reason == TransferFailureReason.permission;
  final hasTimeoutIssue = reason == TransferFailureReason.timeout;
  final hasChecksumIssue = reason == TransferFailureReason.checksum;
  final needsRecovery = transfer.phase == TransferUiPhase.failed ||
      transfer.phase == TransferUiPhase.cancelled;
  if (!needsRecovery) {
    return (
      primaryLabel: null,
      primaryAction: null,
      secondaryLabel: null,
      secondaryAction: null,
    );
  }

  if (hasPermissionIssue) {
    return (
      primaryLabel: AppCopy.text('ui1336b4d6'),
      primaryAction: () {
        if (Zap.isRegistered<PermissionService>()) {
          Zap.find<PermissionService>().openSystemSettings();
        }
      },
      secondaryLabel: AppCopy.text('uif629ec3e'),
      secondaryAction: () => Zap.toNamed(AppRoutes.setupChecklist),
    );
  }
  if (hasTimeoutIssue) {
    return (
      primaryLabel: AppCopy.text('uif629ec3e'),
      primaryAction: () => Zap.toNamed(AppRoutes.setupChecklist),
      secondaryLabel: AppCopy.text('ui79d04770'),
      secondaryAction: () => Zap.toNamed(AppRoutes.history),
    );
  }
  if (hasChecksumIssue) {
    return (
      primaryLabel: AppCopy.text('ui4e4885ac'),
      primaryAction: () => Zap.toNamed(AppRoutes.history),
      secondaryLabel: AppCopy.text('uif629ec3e'),
      secondaryAction: () => Zap.toNamed(AppRoutes.setupChecklist),
    );
  }
  // Receiver-side failures cannot self-serve a Retry: resume-from-byte only
  // engages when the sender retries, and every Retry executor lives inside
  // the send workflows. Lead with actionable guidance over plain navigation.
  return (
    primaryLabel: AppCopy.text('uif629ec3e'),
    primaryAction: () => Zap.toNamed(AppRoutes.setupChecklist),
    secondaryLabel: AppCopy.text('ui79d04770'),
    secondaryAction: () => Zap.toNamed(AppRoutes.history),
  );
}

part of 'transfer_progress_item.dart';

({
  String? primaryLabel,
  VoidCallback? primaryAction,
  String? secondaryLabel,
  VoidCallback? secondaryAction,
}) _deriveFallbackRecoveryAction(ActiveTransfer transfer) {
  final raw = '${transfer.status} ${transfer.detail ?? ''}'.toLowerCase();
  final hasPermissionIssue = raw.contains('permission');
  final hasTimeoutIssue = raw.contains('timeout') || raw.contains('timed out');
  final hasChecksumIssue = raw.contains('checksum') || raw.contains('verify');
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

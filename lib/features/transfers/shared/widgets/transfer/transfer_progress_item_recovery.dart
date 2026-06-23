part of 'transfer_progress_item.dart';

String _buildTransferTrustLabel(ActiveTransfer transfer) {
  if (transfer.phase == TransferUiPhase.verifying) {
    return 'Verifying checksum';
  }
  if (transfer.phase == TransferUiPhase.completed) {
    return 'Transfer verified';
  }
  if (transfer.progress >= 1.0 && transfer.phase.isTerminal) return 'Delivered';
  return 'Encrypted';
}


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
      primaryLabel: 'Open Settings',
      primaryAction: () {
        if (Zap.isRegistered<PermissionService>()) {
          Zap.find<PermissionService>().openSystemSettings();
        }
      },
      secondaryLabel: 'Setup Checklist',
      secondaryAction: () => Zap.toNamed(AppRoutes.setupChecklist),
    );
  }
  if (hasTimeoutIssue) {
    return (
      primaryLabel: 'Setup Checklist',
      primaryAction: () => Zap.toNamed(AppRoutes.setupChecklist),
      secondaryLabel: 'View History',
      secondaryAction: () => Zap.toNamed(AppRoutes.history),
    );
  }
  if (hasChecksumIssue) {
    return (
      primaryLabel: 'View Receipt',
      primaryAction: () => Zap.toNamed(AppRoutes.history),
      secondaryLabel: 'Setup Checklist',
      secondaryAction: () => Zap.toNamed(AppRoutes.setupChecklist),
    );
  }
  return (
    primaryLabel: 'View History',
    primaryAction: () => Zap.toNamed(AppRoutes.history),
    secondaryLabel: 'Setup Checklist',
    secondaryAction: () => Zap.toNamed(AppRoutes.setupChecklist),
  );
}

part of 'transfer_progress_item.dart';

typedef _TransferRecoveryActions = ({
  String? primaryLabel,
  VoidCallback? primaryAction,
  String? secondaryLabel,
  VoidCallback? secondaryAction,
});

const _TransferRecoveryActions _noRecoveryActions = (
  primaryLabel: null,
  primaryAction: null,
  secondaryLabel: null,
  secondaryAction: null,
);

/// Buttons for a failed or cancelled row whose producer set none. Every such
/// row can at least be dismissed, so the card is never a dead end.
_TransferRecoveryActions _deriveFallbackRecoveryAction(
    ActiveTransfer transfer) {
  final needsRecovery = transfer.phase == TransferUiPhase.failed ||
      transfer.phase == TransferUiPhase.cancelled;
  if (!needsRecovery) return _noRecoveryActions;

  final dismissLabel = AppCopy.text('ui265915f3');
  void dismiss() => dismissTransferRow(transfer.id);
  if (transfer.phase == TransferUiPhase.cancelled) {
    return (
      primaryLabel: null,
      primaryAction: null,
      secondaryLabel: dismissLabel,
      secondaryAction: dismiss,
    );
  }

  // Producers state the reason; text matching only covers rows without one,
  // and only on the untranslated source text.
  final reason = transfer.failureReason ??
      inferTransferFailureReason('${transfer.status} ${transfer.detail ?? ''}');
  final (String label, VoidCallback action) = switch (reason) {
    TransferFailureReason.permission => (
        AppCopy.text('ui1336b4d6'),
        () {
          if (Zap.isRegistered<PermissionService>()) {
            Zap.find<PermissionService>().openSystemSettings();
          }
        },
      ),
    TransferFailureReason.checksum => (
        AppCopy.text('ui4e4885ac'),
        () => Zap.toNamed(AppRoutes.history),
      ),
    // A receiver has no way to re-request a file: every transport is started
    // by the sender, and the signalling/backend carry no receiver-to-sender
    // "resend" message (adding one changes the wire protocol). Resume-from-
    // byte engages when the sender retries, so the safe path is to ask the
    // sender out of band; the shortcut copies a ready-made message.
    _ when transfer.isDownload => (
        AppCopy.text('uiCopyResendRequest'),
        () => copyResendRequest(transfer),
      ),
    // A send can be repeated from History, which keeps the file list.
    _ when !transfer.isDownload => (
        AppCopy.text('ui79d04770'),
        () => Zap.toNamed(AppRoutes.history),
      ),
    _ => (
        AppCopy.text('uif629ec3e'),
        () => Zap.toNamed(AppRoutes.setupChecklist),
      ),
  };
  return (
    primaryLabel: label,
    primaryAction: action,
    secondaryLabel: dismissLabel,
    secondaryAction: dismiss,
  );
}

/// The message a receiver can send to ask for the file again.
String resendRequestMessage(ActiveTransfer transfer) {
  final name = transfer.targetLabel?.trim() ?? '';
  return name.isEmpty
      ? AppCopy.text('uiResendRequestUnnamed', [transfer.fileName])
      : AppCopy.text('uiResendRequestNamed', [name, transfer.fileName]);
}

/// "Ask {name} to send it again.", or null when the sender is unnamed.
String? askToResendHint(ActiveTransfer transfer) {
  final name = transfer.targetLabel?.trim() ?? '';
  if (name.isEmpty) return null;
  return AppCopy.text('uiAskNameToSendAgain', [name]);
}

Future<void> copyResendRequest(ActiveTransfer transfer) async {
  await Clipboard.setData(ClipboardData(text: resendRequestMessage(transfer)));
  AppToast.success(
      AppCopy.text('uiResendMessageCopied'));
}

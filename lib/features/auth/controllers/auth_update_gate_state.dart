import 'package:material_ui/material_ui.dart';

class AuthUpdateGateState {
  const AuthUpdateGateState({
    required this.isBlockingUpdate,
    required this.isChecking,
    required this.currentVersionLabel,
    required this.title,
    required this.message,
    required this.primaryActionLabel,
    required this.canDismiss,
    this.secondaryActionLabel,
    this.primaryActionEnabled = true,
    this.onPrimaryAction,
    this.onSecondaryAction,
  });

  final bool isBlockingUpdate;
  final bool isChecking;
  final String currentVersionLabel;
  final String title;
  final String message;
  final String primaryActionLabel;
  final bool canDismiss;
  final String? secondaryActionLabel;
  final bool primaryActionEnabled;
  final VoidCallback? onPrimaryAction;
  final VoidCallback? onSecondaryAction;

  bool get showSecondaryAction =>
      canDismiss && secondaryActionLabel != null && onSecondaryAction != null;
}

AuthUpdateGateState? resolveAuthUpdateGateState({
  required bool isVisible,
  required bool isChecking,
  required bool isBlockingUpdate,
  required String currentVersionLabel,
  required String title,
  required String message,
  required String primaryActionLabel,
  required bool canDismiss,
  required bool primaryActionEnabled,
  required VoidCallback onPrimaryAction,
  String? secondaryActionLabel,
  VoidCallback? onSecondaryAction,
}) {
  if (!isVisible) return null;
  return AuthUpdateGateState(
    isBlockingUpdate: isBlockingUpdate,
    isChecking: isChecking,
    currentVersionLabel: currentVersionLabel,
    title: title,
    message: message,
    primaryActionLabel: primaryActionLabel,
    canDismiss: canDismiss,
    primaryActionEnabled: primaryActionEnabled,
    onPrimaryAction: onPrimaryAction,
    secondaryActionLabel: secondaryActionLabel,
    onSecondaryAction: onSecondaryAction,
  );
}

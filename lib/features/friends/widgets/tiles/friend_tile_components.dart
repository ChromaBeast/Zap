import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

class FriendInitialAvatar extends StatelessWidget {
  final String label;
  final bool isOnline;
  final Color accent;

  const FriendInitialAvatar({
    super.key,
    required this.label,
    required this.isOnline,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            border: Border.all(color: accent.withValues(alpha: 0.16)),
          ),
          alignment: Alignment.center,
          child: Text(
            label.isNotEmpty ? label[0].toUpperCase() : '?',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: accent,
            ),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 13,
            height: 13,
            decoration: BoxDecoration(
              color: isOnline ? AppTokens.tealSignal : theme.dividerColor,
              shape: BoxShape.circle,
              border: Border.all(color: theme.cardColor, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class FriendCardSurface extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color borderColor;
  final EdgeInsetsGeometry padding;

  const FriendCardSurface({
    super.key,
    required this.child,
    required this.borderColor,
    this.onTap,
    this.padding = const EdgeInsets.all(18),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTokens.r28),
          child: Ink(
            padding: padding,
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(AppTokens.r28),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class FriendActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool prominent;
  final bool destructive;

  const FriendActionButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.prominent = false,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: label,
      icon: icon,
      onTap: onPressed,
      variant: destructive
          ? AppButtonVariant.destructive
          : prominent
              ? AppButtonVariant.primary
              : AppButtonVariant.secondary,
      fullWidth: true,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:unishare_app/core/theme/app_theme.dart';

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
            gradient: LinearGradient(
              colors: [
                accent.withValues(alpha: 0.16),
                accent.withValues(alpha: 0.08),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            border: Border.all(color: accent.withValues(alpha: 0.16)),
          ),
          alignment: Alignment.center,
          child: Text(
            label.isNotEmpty ? label[0].toUpperCase() : '?',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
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
              color: isOnline ? const Color(0xFF00B8A9) : theme.dividerColor,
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
          borderRadius: BorderRadius.circular(28),
          child: Ink(
            padding: padding,
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(28),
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
    final baseColor = destructive ? Colors.red.shade600 : AppTheme.primaryColor;

    return SizedBox(
      height: 48,
      child: TextButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        style: TextButton.styleFrom(
          foregroundColor: prominent ? Colors.white : baseColor,
          backgroundColor:
              prominent ? baseColor : baseColor.withValues(alpha: 0.08),
          disabledForegroundColor: baseColor.withValues(alpha: 0.4),
          disabledBackgroundColor: baseColor.withValues(alpha: 0.05),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: prominent
                ? BorderSide.none
                : BorderSide(color: baseColor.withValues(alpha: 0.12)),
          ),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class FriendIconButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback? onPressed;

  const FriendIconButton({
    super.key,
    required this.isFavorite,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isFavorite ? const Color(0xFFF4B73B) : AppTheme.primaryColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: isFavorite ? 0.16 : 0.07),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isFavorite
                  ? color.withValues(alpha: 0.12)
                  : theme.dividerColor.withValues(alpha: 0.7),
            ),
          ),
          child: Icon(
            isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
            color: isFavorite ? const Color(0xFFF1A91B) : color,
            size: 20,
          ),
        ),
      ),
    );
  }
}

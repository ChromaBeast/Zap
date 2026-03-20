import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';

class OnlineAvatarBadge extends StatelessWidget {
  final Friend friend;

  const OnlineAvatarBadge({super.key, required this.friend});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Text(
            friend.friendDisplayName.isNotEmpty
                ? friend.friendDisplayName[0].toUpperCase()
                : '?',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryColor,
            ),
          ),
        ),
        Obx(() {
          final isOnline = friend.isOnline.value;
          return Positioned(
            bottom: -1,
            right: -1,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: isOnline ? AppTheme.accentTeal : theme.dividerColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: theme.cardColor,
                  width: 1.5,
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class FriendSubtitle extends StatelessWidget {
  final Friend friend;

  const FriendSubtitle({super.key, required this.friend});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);
    return Obx(() {
      final isOnline = friend.isOnline.value;
      return Row(
        children: [
          Flexible(
            child: Text(
              friend.friendEmail,
              style: TextStyle(
                color: muted,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: (isOnline ? AppTheme.accentTeal : muted)
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              isOnline ? 'Online' : 'Offline',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isOnline ? AppTheme.accentTeal : muted,
              ),
            ),
          ),
        ],
      );
    });
  }
}

class FriendActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool primary;
  final Color? accent;

  const FriendActionButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.primary = false,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final color = accent ?? Theme.of(context).colorScheme.onSurface;
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: primary ? Colors.white : color,
        backgroundColor: primary ? color : color.withValues(alpha: 0.08),
        disabledForegroundColor: color.withValues(alpha: 0.4),
        disabledBackgroundColor: color.withValues(alpha: 0.05),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class FriendFavoriteButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback? onPressed;

  const FriendFavoriteButton({
    super.key,
    required this.isFavorite,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        backgroundColor: Colors.amber.withValues(alpha: isFavorite ? 0.14 : 0.08),
      ),
      icon: Icon(
        isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
        color: isFavorite ? Colors.amber.shade700 : Theme.of(context).hintColor,
        size: 20,
      ),
      tooltip: isFavorite ? 'Unfavorite' : 'Favorite',
    );
  }
}

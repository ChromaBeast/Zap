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
          padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: CircleAvatar(
            radius: 26,
            backgroundColor: theme.cardColor,
            child: CircleAvatar(
              radius: 24,
              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.12),
              child: Text(
                friend.friendDisplayName.isNotEmpty
                    ? friend.friendDisplayName[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ),
          ),
        ),
        Obx(() {
          final isOnline = friend.isOnline.value;
          return Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: isOnline ? Colors.green : theme.dividerColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: theme.cardColor,
                  width: 2,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          friend.friendEmail,
          style: TextStyle(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class FriendMenuButton extends StatelessWidget {
  final Friend friend;
  final VoidCallback? onFavorite;
  final VoidCallback? onRemove;
  final VoidCallback? onSendFile;

  const FriendMenuButton({
    super.key,
    required this.friend,
    this.onFavorite,
    this.onRemove,
    this.onSendFile,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      onSelected: (value) {
        switch (value) {
          case 'send':
            onSendFile?.call();
          case 'favorite':
            onFavorite?.call();
          case 'remove':
            onRemove?.call();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'send',
          enabled: friend.isOnline.value,
          child: Row(
            children: [
              Icon(
                Icons.send,
                size: 20,
                color: friend.isOnline.value
                    ? AppTheme.primaryColor
                    : Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.55),
              ),
              const SizedBox(width: 12),
              Text(
                'Send File',
                style: TextStyle(
                  color: friend.isOnline.value
                      ? null
                      : Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'favorite',
          child: Row(
            children: [
              Icon(
                friend.isFavorite ? Icons.star : Icons.star_border,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(friend.isFavorite
                  ? 'Remove from Favorites'
                  : 'Add to Favorites'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'remove',
          child: Row(
            children: [
              Icon(Icons.person_remove, size: 20, color: Colors.red),
              SizedBox(width: 12),
              Text('Remove Friend', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }
}

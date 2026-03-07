import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';

class FriendListTile extends StatelessWidget {
  final Friend friend;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;
  final VoidCallback? onRemove;
  final VoidCallback? onSendFile;

  const FriendListTile({
    super.key,
    required this.friend,
    this.onTap,
    this.onFavorite,
    this.onRemove,
    this.onSendFile,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: _OnlineAvatarBadge(friend: friend),
        title: Row(
          children: [
            Expanded(
              child: Text(
                friend.friendDisplayName,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
            if (friend.isFavorite)
              const Icon(Icons.star, color: Colors.amber, size: 20),
          ],
        ),
        subtitle: _FriendSubtitle(friend: friend),
        trailing: _FriendMenuButton(
          friend: friend,
          onFavorite: onFavorite,
          onRemove: onRemove,
          onSendFile: onSendFile,
        ),
        onTap: onTap,
      ),
    );
  }
}

class _OnlineAvatarBadge extends StatelessWidget {
  final Friend friend;

  const _OnlineAvatarBadge({required this.friend});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
          child: Text(
            friend.friendDisplayName.isNotEmpty
                ? friend.friendDisplayName[0].toUpperCase()
                : '?',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
        ),
        Obx(() {
          if (friend.isOnline.value) {
            return Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).cardColor,
                    width: 2,
                  ),
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        }),
      ],
    );
  }
}

class _FriendSubtitle extends StatelessWidget {
  final Friend friend;

  const _FriendSubtitle({required this.friend});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Text(
          friend.friendEmail,
          style: TextStyle(
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Obx(() => Text(
          friend.isOnline.value ? 'Online' : 'Offline',
          style: TextStyle(
            color: friend.isOnline.value
                ? Colors.green
                : Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.55),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        )),
      ],
    );
  }
}

class _FriendMenuButton extends StatelessWidget {
  final Friend friend;
  final VoidCallback? onFavorite;
  final VoidCallback? onRemove;
  final VoidCallback? onSendFile;

  const _FriendMenuButton({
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

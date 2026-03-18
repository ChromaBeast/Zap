import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/friends/widgets/tiles/friend_tile_components.dart';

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
    final theme = Theme.of(context);
    final borderColor = theme.dividerColor.withValues(alpha: 0.6);

    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OnlineAvatarBadge(friend: friend),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          friend.friendDisplayName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        FriendSubtitle(friend: friend),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: onFavorite,
                    icon: Icon(
                      friend.isFavorite ? Icons.star : Icons.star_border,
                      color: friend.isFavorite ? Colors.amber : null,
                    ),
                    tooltip: friend.isFavorite
                        ? 'Remove from Favorites'
                        : 'Add to Favorites',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Obx(() {
                    final isOnline = friend.isOnline.value;
                    return FilledButton.icon(
                      onPressed: isOnline ? onSendFile : null,
                      icon: const Icon(Icons.send, size: 18),
                      label: Text(isOnline ? 'Send File' : 'Offline'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: onRemove,
                    icon: const Icon(Icons.person_remove, size: 18),
                    label: const Text('Remove'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: BorderSide(color: Colors.red.withValues(alpha: 0.4)),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}


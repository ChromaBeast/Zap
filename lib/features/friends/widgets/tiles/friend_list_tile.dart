import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/widgets/surfaces/app_card.dart';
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: onTap,
        color: theme.cardColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                OnlineAvatarBadge(friend: friend),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        friend.friendDisplayName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      FriendSubtitle(friend: friend),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FriendFavoriteButton(
                  isFavorite: friend.isFavorite,
                  onPressed: onFavorite,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Obx(() {
                  final isOnline = friend.isOnline.value;
                  return FriendActionButton(
                    icon: Icons.send_rounded,
                    label: isOnline ? 'Send File' : 'Offline',
                    onPressed: isOnline ? onSendFile : null,
                    primary: true,
                    accent:
                        isOnline ? AppTheme.primaryColor : theme.hintColor,
                  );
                }),
                FriendActionButton(
                  icon: Icons.person_remove_outlined,
                  label: 'Remove',
                  onPressed: onRemove,
                  accent: Colors.red.shade600,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/friends/widgets/tiles/friend_tile_components.dart';

class FriendListTile extends StatelessWidget {
  final Friend friend;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;
  final VoidCallback? onRemove;
  final VoidCallback? onSendFile;
  final VoidCallback? onBlock;

  const FriendListTile({
    super.key,
    required this.friend,
    this.onTap,
    this.onFavorite,
    this.onRemove,
    this.onSendFile,
    this.onBlock,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final isOnline = friend.isOnline.value;
      final displayName = friend.friendDisplayName.trim();
      final email = friend.friendEmail.trim();
      final primaryLabel = displayName.isNotEmpty ? displayName : email;
      final hasDistinctEmail = displayName.isNotEmpty &&
          displayName.toLowerCase() != email.toLowerCase();
      final secondaryLabel =
          hasDistinctEmail ? email : (isOnline ? 'Online now' : 'Offline');
      final accent = isOnline
          ? AppTheme.primaryColor
          : theme.colorScheme.onSurface.withValues(alpha: 0.38);

      return FriendCardSurface(
        onTap: onTap,
        borderColor: isOnline
            ? AppTheme.primaryColor.withValues(alpha: 0.16)
            : theme.dividerColor.withValues(alpha: 0.85),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FriendInitialAvatar(
                  label: primaryLabel,
                  isOnline: isOnline,
                  accent: accent,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          primaryLabel,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          secondaryLabel,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.62),
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FriendIconButton(
                      isFavorite: friend.isFavorite,
                      onPressed: onFavorite,
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'More actions',
                      onSelected: (value) {
                        switch (value) {
                          case 'block':
                            onBlock?.call();
                            return;
                          case 'remove':
                            onRemove?.call();
                            return;
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem<String>(
                          value: 'remove',
                          child: Text('Remove'),
                        ),
                        PopupMenuItem<String>(
                          value: 'block',
                          child: Text('Block'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FriendActionButton(
                    icon: Icons.send_rounded,
                    label: 'Send',
                    onPressed: isOnline ? onSendFile : null,
                    prominent: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FriendActionButton(
                    icon: Icons.person_remove_alt_1_rounded,
                    label: 'Remove',
                    onPressed: onRemove,
                    destructive: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

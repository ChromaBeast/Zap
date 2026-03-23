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

    return Obx(() {
      final isOnline = friend.isOnline.value;
      final primaryLabel = friend.friendDisplayName.trim().isNotEmpty
          ? friend.friendDisplayName.trim()
          : friend.friendEmail.trim();
      final accent = isOnline ? AppTheme.primaryColor : theme.hintColor;

      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(28),
            child: Ink(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: isOnline
                      ? AppTheme.primaryColor.withValues(alpha: 0.16)
                      : theme.dividerColor.withValues(alpha: 0.85),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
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
                              friend.friendEmail,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.62),
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (friend.isFavorite) ...[
                              const SizedBox(height: 10),
                              const FriendMetaPill(
                                label: 'Favorite',
                                color: Color(0xFFF1A91B),
                                icon: Icons.star_rounded,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      FriendIconButton(
                        isFavorite: friend.isFavorite,
                        onPressed: onFavorite,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FriendActionChip(
                        icon: Icons.send_rounded,
                        label: isOnline ? 'Send File' : 'Wait for Online',
                        onPressed: isOnline ? onSendFile : null,
                        emphasized: isOnline,
                        color:
                            isOnline ? AppTheme.primaryColor : theme.hintColor,
                      ),
                      FriendActionChip(
                        icon: Icons.person_remove_alt_1_rounded,
                        label: 'Remove',
                        onPressed: onRemove,
                        color: Colors.red.shade600,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

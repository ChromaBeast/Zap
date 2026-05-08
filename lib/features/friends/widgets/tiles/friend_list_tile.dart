import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/friends/models/friend_model.dart';

const _onlineFriendColor = Color(0xFF2EAD62);

class FriendListTile extends StatelessWidget {
  final Friend friend;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;
  final VoidCallback? onToggleFavorite;

  const FriendListTile({
    super.key,
    required this.friend,
    this.onTap,
    this.onRemove,
    this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppSignalBuilder(() {
      final label = _friendLabel(friend);
      final email = friend.friendEmail.trim();
      final showEmail = email.isNotEmpty && email.toLowerCase() != label;

      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                _FriendManagementAvatar(
                  label: label,
                  isOnline: friend.isOnline.value,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (showEmail) ...[
                        const SizedBox(height: 4),
                        Text(
                          email,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.62),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'More actions',
                  onSelected: (value) {
                    if (value == 'favorite') {
                      onToggleFavorite?.call();
                    }
                    if (value == 'remove') {
                      onRemove?.call();
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem<String>(
                      value: 'favorite',
                      child:
                          Text(friend.isFavorite ? 'Unfavorite' : 'Favorite'),
                    ),
                    const PopupMenuItem<String>(
                      value: 'remove',
                      child: Text('Remove'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _FriendManagementAvatar extends StatelessWidget {
  const _FriendManagementAvatar({
    required this.label,
    required this.isOnline,
  });

  final String label;
  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CircleAvatar(
      radius: 24,
      backgroundColor: isOnline
          ? _onlineFriendColor.withValues(alpha: 0.14)
          : theme.colorScheme.surfaceContainerHighest,
      child: isOnline
          ? Text(
              label.characters.first.toUpperCase(),
              style: const TextStyle(
                color: _onlineFriendColor,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            )
          : Icon(
              Icons.person_rounded,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.36),
            ),
    );
  }
}

String _friendLabel(Friend friend) {
  if (friend.friendDisplayName.trim().isNotEmpty) {
    return friend.friendDisplayName.trim();
  }
  final email = friend.friendEmail.trim();
  if (email.contains('@')) {
    return email.split('@').first.toLowerCase();
  }
  return email.isNotEmpty ? email : 'Friend';
}

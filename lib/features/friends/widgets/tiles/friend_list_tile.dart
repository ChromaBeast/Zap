import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/core/widgets/widgets.dart';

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
      final showEmail = friend.friendDisplayName.trim().isEmpty;

      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTokens.r18),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                _FriendManagementAvatar(
                  label: label,
                  isOnline: friend.isOnline.value,
                  photoUrl: friend.photoUrl,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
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
                  tooltip: AppCopy.text('ui3074e04b'),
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
                      child: Text(friend.isFavorite
                          ? AppCopy.text('uiccc53ed6')
                          : AppCopy.text('ui7c6c19ed')),
                    ),
                    PopupMenuItem<String>(
                      value: 'remove',
                      child: Text(AppCopy.text('ui21a5901d')),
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
    this.photoUrl,
  });

  final String label;
  final bool isOnline;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final avatar = AppAvatar(
      size: 48,
      imageUrl: photoUrl,
      initials: label.isNotEmpty ? label[0].toUpperCase() : '?',
      statusColor: isOnline ? AppTokens.signalGreen : Colors.grey,
    );
    if (isOnline) return avatar;
    return Semantics(
      label: AppCopy.text('uif42ffecf'),
      child: Tooltip(
        message: AppCopy.text('uif42ffecf'),
        child: avatar,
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

import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/widgets/tiles/friend_tile_components.dart';

/// Figma "Friend Tile" (Type=Friend / Friend offline).
class FriendListTile extends StatelessWidget {
  final Friend friend;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;
  final VoidCallback? onToggleFavorite;
  final VoidCallback? onSend;
  final bool selected;

  /// False inside an "Offline" section, whose header already says so. The row
  /// then shows the email: a friend can change their name to look like another.
  final bool showOfflineStatus;

  const FriendListTile({
    super.key,
    required this.friend,
    this.onTap,
    this.onRemove,
    this.onToggleFavorite,
    this.onSend,
    this.selected = false,
    this.showOfflineStatus = true,
  });

  String _announcement(String label, String statusText) {
    final email = friend.friendEmail.trim();
    return [
      label,
      statusText,
      // Shown instead of the status, so announce it as well.
      if (!friend.isOnline.value && !showOfflineStatus && email.isNotEmpty)
        email,
      if (friend.isFavorite) AppCopy.text('ui7c6c19ed'),
    ].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final label = friendLabel(friend);
      final online = friend.isOnline.value;
      final email = friend.friendEmail.trim();
      final statusText =
          online ? AppCopy.text('uibc3b88aa') : AppCopy.text('uif42ffecf');
      final subtitle = online || !showOfflineStatus
          ? (email == label ? null : email)
          : statusText;
      final visibleText = online ? (subtitle ?? statusText) : subtitle;
      final radius = BorderRadius.circular(AppTokens.r16);

      return Material(
        color: selected
            ? AppTokens.signalBlue.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            child: Row(
              children: [
                Expanded(
                  // One announcement: name, presence and favorite. The action
                  // buttons stay separate focus targets.
                  child: Semantics(
                    container: true,
                    button: onTap != null,
                    onTap: onTap,
                    label: _announcement(label, statusText),
                    excludeSemantics: true,
                    child: Row(
                      children: [
                        FriendAvatar(
                          label: label,
                          photoUrl: friend.photoUrl,
                          online: online,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FriendTileText(
                              title: label, subtitle: visibleText),
                        ),
                        if (friend.isFavorite) ...[
                          Icon(
                            LucideIcons.star,
                            size: 16,
                            color: AppTokens.warningStrong,
                          ),
                          const SizedBox(width: 4),
                        ],
                      ],
                    ),
                  ),
                ),
                if (onSend != null)
                  FriendIconButton(
                    icon: LucideIcons.send,
                    tooltip: AppCopy.text('ui13788018'),
                    onPressed: onSend,
                  ),
                _FriendTileMenu(
                  onToggleFavorite: onToggleFavorite,
                  onRemove: onRemove,
                  friend: friend,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

String friendLabel(Friend friend) {
  if (friend.friendDisplayName.trim().isNotEmpty) {
    return friend.friendDisplayName.trim();
  }
  final email = friend.friendEmail.trim();
  if (email.contains('@')) {
    return email.split('@').first.toLowerCase();
  }
  return email.isNotEmpty ? email : AppCopy.text('uiTargetFriendFallback');
}

class _FriendTileMenu extends StatelessWidget {
  const _FriendTileMenu({
    required this.onToggleFavorite,
    required this.onRemove,
    required this.friend,
  });

  final void Function()? onToggleFavorite;
  final void Function()? onRemove;
  final Friend friend;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: AppCopy.text('ui3074e04b'),
      icon: Icon(
        LucideIcons.ellipsis,
        size: 20,
        color: AppTokens.textFor(context),
      ),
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
    );
  }
}

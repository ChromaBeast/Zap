import 'package:flutter/material.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/friends/widgets/friend_tile_components.dart';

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
        leading: OnlineAvatarBadge(friend: friend),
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
        subtitle: FriendSubtitle(friend: friend),
        trailing: FriendMenuButton(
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

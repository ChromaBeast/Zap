import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/friends/controllers/friends_controller.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/friends/widgets/states/friends_empty_state.dart';
import 'package:unishare_app/features/friends/widgets/tiles/friend_list_tile.dart';

class FriendsTab extends StatelessWidget {
  final FriendsController controller;

  const FriendsTab({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.friends.isEmpty) {
        return const FriendsEmptyState(
          icon: Icons.people_outline,
          message: 'No friends yet',
          hint: 'Add someone you trust and they will appear here beautifully.',
        );
      }

      final favorites = _sortFriends(
        controller.friends.where((friend) => friend.isFavorite),
      );
      final others = _sortFriends(
        controller.friends.where((friend) => !friend.isFavorite),
      );

      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 104),
        children: [
          if (favorites.isNotEmpty) ...[
            const _FriendsGroupHeader(
              title: 'Favorites',
              subtitle: 'Your quickest and most trusted people.',
            ),
            const SizedBox(height: 10),
            ...favorites.map(
              (friend) => FriendListTile(
                friend: friend,
                onFavorite: () => controller.toggleFavorite(friend),
                onRemove: () => controller.removeFriend(friend),
                onSendFile: () => controller.sendFileToFriend(friend),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (others.isNotEmpty) ...[
            const _FriendsGroupHeader(
              title: 'All Friends',
              subtitle: 'Online friends naturally float toward the top.',
            ),
            const SizedBox(height: 10),
            ...others.map(
              (friend) => FriendListTile(
                friend: friend,
                onFavorite: () => controller.toggleFavorite(friend),
                onRemove: () => controller.removeFriend(friend),
                onSendFile: () => controller.sendFileToFriend(friend),
              ),
            ),
          ],
        ],
      );
    });
  }

  List<Friend> _sortFriends(Iterable<Friend> friends) {
    final sorted = friends.toList();
    sorted.sort((a, b) {
      final onlineCompare = (b.isOnline.value ? 1 : 0).compareTo(
        a.isOnline.value ? 1 : 0,
      );
      if (onlineCompare != 0) return onlineCompare;

      final nameA = a.friendDisplayName.trim().toLowerCase();
      final nameB = b.friendDisplayName.trim().toLowerCase();
      if (nameA.isNotEmpty && nameB.isNotEmpty) {
        return nameA.compareTo(nameB);
      }
      return a.friendEmail.toLowerCase().compareTo(b.friendEmail.toLowerCase());
    });
    return sorted;
  }
}

class _FriendsGroupHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _FriendsGroupHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.58),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

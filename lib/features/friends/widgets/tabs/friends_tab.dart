import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/friends/controllers/friends_controller.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/friends/widgets/states/friends_empty_state.dart';
import 'package:unishare_app/features/friends/widgets/tiles/friend_list_tile.dart';

class FriendsTab extends StatelessWidget {
  final FriendsController controller;
  final double bottomPadding;

  const FriendsTab({
    super.key,
    required this.controller,
    this.bottomPadding = 104,
  });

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
          hint: 'Add a friend to start sharing.',
        );
      }

      final favorites = _sortFriends(
        controller.friends.where((friend) => friend.isFavorite),
      );
      final others = _sortFriends(
        controller.friends.where((friend) => !friend.isFavorite),
      );

      return ListView(
        padding: EdgeInsets.fromLTRB(20, 4, 20, bottomPadding),
        children: [
          if (favorites.isNotEmpty) ...[
            const _FriendsGroupHeader(
              title: 'Favorites',
            ),
            const SizedBox(height: 10),
            ...favorites.map(
              (friend) => FriendListTile(
                friend: friend,
                onFavorite: () => controller.toggleFavorite(friend),
                onRemove: () => controller.removeFriend(friend),
                onSendFile: () => controller.sendFileToFriend(friend),
                onBlock: () => controller.blockFriend(friend),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (others.isNotEmpty) ...[
            const _FriendsGroupHeader(
              title: 'All Friends',
            ),
            const SizedBox(height: 10),
            ...others.map(
              (friend) => FriendListTile(
                friend: friend,
                onFavorite: () => controller.toggleFavorite(friend),
                onRemove: () => controller.removeFriend(friend),
                onSendFile: () => controller.sendFileToFriend(friend),
                onBlock: () => controller.blockFriend(friend),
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

  const _FriendsGroupHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
      ),
    );
  }
}

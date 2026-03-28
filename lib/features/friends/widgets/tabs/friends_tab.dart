import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/friends/controllers/friends_controller.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/friends/widgets/states/friends_empty_state.dart';
import 'package:unishare_app/features/friends/widgets/tiles/friend_list_tile.dart';
import 'package:unishare_app/shared/widgets/surfaces/responsive_content.dart';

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
      final list = controller.friends;
      if (controller.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      if (list.isEmpty) {
        return const ResponsiveContent(
          child: FriendsEmptyState(
            icon: Icons.people_outline,
            message: 'No friends yet',
            hint: 'Add a friend to start sharing.',
          ),
        );
      }

      final friends = _sortFriends(list);

      return LayoutBuilder(
        builder: (context, constraints) {
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: appContentMaxWidth(constraints.maxWidth),
              ),
              child: ListView.builder(
                padding: EdgeInsets.fromLTRB(20, 4, 20, bottomPadding),
                itemCount: friends.length,
                itemBuilder: (context, index) {
                  final friend = friends[index];
                  return FriendListTile(
                    friend: friend,
                    onRemove: () => controller.removeFriend(friend),
                  );
                },
              ),
            ),
          );
        },
      );
    });
  }

  List<Friend> _sortFriends(Iterable<Friend> friends) {
    final sorted = friends.toList();
    sorted.sort((a, b) {
      final onlineCompare =
          (b.isOnline.value ? 1 : 0).compareTo(a.isOnline.value ? 1 : 0);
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

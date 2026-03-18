import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/friends/controllers/friends_controller.dart';
import 'package:unishare_app/features/friends/widgets/tiles/friend_list_tile.dart';
import 'package:unishare_app/features/friends/widgets/states/friends_empty_state.dart';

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
          hint: 'Tap the + icon to add friends',
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.friends.length,
        itemBuilder: (context, index) {
          final friend = controller.friends[index];
          return FriendListTile(
            friend: friend,
            onFavorite: () => controller.toggleFavorite(friend),
            onRemove: () => controller.removeFriend(friend),
            onSendFile: () => controller.sendFileToFriend(friend),
          );
        },
      );
    });
  }
}


import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/features/friends/controllers/friends_controller.dart';

import 'package:unishare_app/features/friends/widgets/friend_list_tile.dart';
import 'package:unishare_app/features/friends/widgets/friend_request_tile.dart';
import 'package:unishare_app/features/friends/widgets/outgoing_request_tile.dart';

class FriendsScreen extends GetView<FriendsController> {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text(
            'Friends',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(
              onPressed: () => Get.toNamed(AppRoutes.addFriend),
              icon: const Icon(Icons.person_add),
              tooltip: 'Add Friend',
            ),
          ],
          bottom: TabBar(
            indicatorColor: AppTheme.primaryColor,
            labelColor: AppTheme.primaryColor,
            unselectedLabelColor:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
            tabs: const [
              Tab(text: 'Friends'),
              Tab(text: 'Requests'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _FriendsTab(controller: controller),
            _RequestsTab(controller: controller),
          ],
        ),
      ),
    );
  }
}

// ─── Friends Tab ────────────────────────────────────────────────────────────

class _FriendsTab extends StatelessWidget {
  final FriendsController controller;

  const _FriendsTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.friends.isEmpty) {
        return _EmptyState(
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

// ─── Requests Tab ───────────────────────────────────────────────────────────

class _RequestsTab extends StatelessWidget {
  final FriendsController controller;

  const _RequestsTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final incoming = controller.incomingRequests;
      final outgoing = controller.outgoingRequests;

      if (incoming.isEmpty && outgoing.isEmpty) {
        return _EmptyState(
          icon: Icons.inbox_outlined,
          message: 'No pending requests',
          hint: 'Send a friend request to connect with others',
        );
      }

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (incoming.isNotEmpty) ...[
            _SectionHeader(title: 'Received', count: incoming.length),
            const SizedBox(height: 8),
            ...incoming.map(
              (req) => FriendRequestTile(
                request: req,
                onAccept: () => controller.acceptRequest(req),
                onReject: () => controller.rejectRequest(req),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (outgoing.isNotEmpty) ...[
            _SectionHeader(title: 'Sent', count: outgoing.length),
            const SizedBox(height: 8),
            ...outgoing.map(
              (req) => OutgoingRequestTile(
                request: req,
                onCancel: () => controller.cancelOutgoingRequest(req),
              ),
            ),
          ],
        ],
      );
    });
  }
}

// ─── Shared Helpers ─────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;

  const _SectionHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String hint;

  const _EmptyState({
    required this.icon,
    required this.message,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 80,
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hint,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }
}

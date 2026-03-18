import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/features/friends/controllers/friends_controller.dart';
import 'package:unishare_app/features/friends/widgets/tiles/friend_request_tile.dart';
import 'package:unishare_app/features/friends/widgets/tiles/outgoing_request_tile.dart';
import 'package:unishare_app/features/friends/widgets/states/friends_empty_state.dart';

class RequestsTab extends StatelessWidget {
  final FriendsController controller;

  const RequestsTab({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final incoming = controller.incomingRequests;
      final outgoing = controller.outgoingRequests;

      if (incoming.isEmpty && outgoing.isEmpty) {
        return const FriendsEmptyState(
          icon: Icons.inbox_outlined,
          message: 'No pending requests',
          hint: 'Send a friend request to connect with others',
        );
      }

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (incoming.isNotEmpty) ...[
            SectionHeader(title: 'Received', count: incoming.length),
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
            SectionHeader(title: 'Sent', count: outgoing.length),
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

class SectionHeader extends StatelessWidget {
  final String title;
  final int count;

  const SectionHeader({super.key, required this.title, required this.count});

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


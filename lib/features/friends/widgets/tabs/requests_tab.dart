import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/friends/controllers/friends_controller.dart';
import 'package:unishare_app/features/friends/widgets/states/friends_empty_state.dart';
import 'package:unishare_app/features/friends/widgets/tiles/friend_request_tile.dart';
import 'package:unishare_app/features/friends/widgets/tiles/outgoing_request_tile.dart';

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
          hint:
              'New invites and replies will gather here the moment they arrive.',
        );
      }

      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 104),
        children: [
          if (incoming.isNotEmpty) ...[
            _SectionHeader(
              title: 'Received',
              count: incoming.length,
              subtitle: 'People who want to connect with you.',
            ),
            const SizedBox(height: 10),
            ...incoming.map(
              (req) => FriendRequestTile(
                request: req,
                onAccept: () => controller.acceptRequest(req),
                onReject: () => controller.rejectRequest(req),
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (outgoing.isNotEmpty) ...[
            _SectionHeader(
              title: 'Sent',
              count: outgoing.length,
              subtitle: 'Requests that are still waiting for a response.',
            ),
            const SizedBox(height: 10),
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

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final String subtitle;

  const _SectionHeader({
    required this.title,
    required this.count,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Column(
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
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: theme.dividerColor.withValues(alpha: 0.75),
            ),
          ),
          child: Text(
            '$count',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

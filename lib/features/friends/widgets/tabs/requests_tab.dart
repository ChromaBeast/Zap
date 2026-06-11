import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/widgets/states/friends_empty_state.dart';
import 'package:zap/features/friends/widgets/tiles/friend_request_tile.dart';
import 'package:zap/features/friends/widgets/tiles/outgoing_request_tile.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class RequestsTab extends StatelessWidget {
  final FriendsFeatureState controller;
  final double bottomPadding;

  const RequestsTab({
    super.key,
    required this.controller,
    this.bottomPadding = 104.0,
  });

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final incoming = controller.incomingRequests;
      final outgoing = controller.outgoingRequests;

      if (incoming.isEmpty && outgoing.isEmpty) {
        return const ResponsiveContent(
          child: FriendsEmptyState(
            icon: Icons.inbox_outlined,
            message: 'No pending requests',
            hint: 'New requests will show up here.',
          ),
        );
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: appContentMaxWidth(constraints.maxWidth),
              ),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  ZapTokens.space20,
                  ZapTokens.space12,
                  ZapTokens.space20,
                  bottomPadding,
                ),
                children: [
                  if (incoming.isNotEmpty) ...[
                    _SectionHeader(
                      title: 'Received',
                      count: incoming.length,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: controller.isProcessing.value
                                ? null
                                : () => _confirmBulkAction(
                                      context,
                                      title: 'Accept all requests?',
                                      message:
                                          'This will accept ${incoming.length} incoming requests.',
                                      action:
                                          controller.acceptAllIncomingRequests,
                                    ),
                            icon: const Icon(Icons.done_all_rounded),
                            label: const Text('Accept All'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: controller.isProcessing.value
                                ? null
                                : () => _confirmBulkAction(
                                      context,
                                      title: 'Decline all requests?',
                                      message:
                                          'This will decline ${incoming.length} incoming requests.',
                                      action:
                                          controller.declineAllIncomingRequests,
                                    ),
                            icon: const Icon(Icons.clear_all_rounded),
                            label: const Text('Decline All'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...incoming.map(
                      (req) => FriendRequestTile(
                        request: req,
                        onAccept: () => controller.acceptRequest(req),
                        onReject: () => controller.rejectRequest(req),
                        onBlock: () => controller.blockRequester(req),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (outgoing.isNotEmpty) ...[
                    _SectionHeader(
                      title: 'Sent',
                      count: outgoing.length,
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
              ),
            ),
          );
        },
      );
    });
  }
}

Future<void> _confirmBulkAction(
  BuildContext context, {
  required String title,
  required String message,
  required Future<void> Function() action,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Confirm'),
        ),
      ],
    ),
  );
  if (confirmed == true) {
    await action();
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;

  const _SectionHeader({
    required this.title,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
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

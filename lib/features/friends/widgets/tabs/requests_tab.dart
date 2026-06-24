import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/core/widgets/zap_empty_state.dart';
import 'package:zap/features/friends/widgets/tiles/friend_request_tile.dart';
import 'package:zap/features/friends/widgets/tiles/outgoing_request_tile.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'requests_tab_helpers.dart';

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
          child: ZapEmptyState(
            iconData: Icons.inbox_outlined,
            headline: 'No pending requests',
            subtext: 'New requests will show up here.',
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
                    SectionHeader(
                      title: 'Received',
                      count: incoming.length,
                      trailing: PopupMenuButton<String>(
                        icon: const Icon(Icons.more_horiz_rounded),
                        tooltip: 'Bulk Actions',
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        onSelected: (val) {
                          if (val == 'accept_all') {
                            confirmBulkAction(
                              context,
                              title: 'Accept all requests?',
                              message: 'This will accept ${incoming.length} incoming requests.',
                              action: controller.acceptAllIncomingRequests,
                            );
                          } else if (val == 'decline_all') {
                            confirmBulkAction(
                              context,
                              title: 'Decline all requests?',
                              message: 'This will decline ${incoming.length} incoming requests.',
                              action: controller.declineAllIncomingRequests,
                            );
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: 'accept_all',
                            child: Text('Accept All'),
                          ),
                          const PopupMenuItem(
                            value: 'decline_all',
                            child: Text('Decline All'),
                          ),
                        ],
                      ),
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
                    SectionHeader(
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

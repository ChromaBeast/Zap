import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_request_model.dart';
import 'package:zap/core/widgets/app_empty_state.dart';
import 'package:zap/features/friends/widgets/tiles/friend_request_tile.dart';
import 'package:zap/features/friends/widgets/tiles/friend_tile_components.dart';
import 'package:zap/features/friends/widgets/tiles/outgoing_request_tile.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart'
    show ResponsiveContent, appContentMaxWidth;
import 'package:zap/core/theme/app_tokens.dart';
import 'requests_tab_helpers.dart';

/// Received or Sent requests as grouped cards (Figma Friends / Requests).
class RequestsTab extends StatelessWidget {
  final FriendsFeatureState controller;
  final double bottomPadding;
  final double horizontalPadding;

  /// The Received tab lists incoming requests and the Sent tab outgoing ones.
  final bool showIncoming;
  final bool showOutgoing;

  const RequestsTab({
    super.key,
    this.showIncoming = true,
    this.showOutgoing = true,
    required this.controller,
    this.bottomPadding = 104.0,
    this.horizontalPadding = AppTokens.space16,
  });

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final List<FriendRequest> incoming =
          showIncoming ? controller.incomingRequests : const [];
      final outgoing = showOutgoing ? controller.outgoingRequests : const [];

      if (incoming.isEmpty && outgoing.isEmpty) {
        return ResponsiveContent(
          child: AppEmptyState(
            icon: const FriendEmptyIcon(icon: Icons.inbox_outlined),
            headline: AppCopy.text('uiNoPendingRequests'),
            subtext: AppCopy.text('uiNoPendingRequestsBody'),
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
                  horizontalPadding,
                  0,
                  horizontalPadding,
                  bottomPadding,
                ),
                children: [
                  if (incoming.isNotEmpty) ...[
                    FriendSectionLabel(
                      text: '${AppCopy.text('ui5cf817d2')} · '
                          '${incoming.length}',
                      trailing: _BulkActions(
                        count: incoming.length,
                        controller: controller,
                      ),
                    ),
                    _IncomingRequestsCard(
                      incoming: incoming,
                      controller: controller,
                    ),
                  ],
                  if (outgoing.isNotEmpty) ...[
                    FriendSectionLabel(
                      text: '${AppCopy.text('uie28dfb9f')} · '
                          '${outgoing.length}',
                    ),
                    FriendGroupCard(
                      children: [
                        for (final request in outgoing)
                          OutgoingRequestTile(
                            request: request,
                            onCancel: () =>
                                controller.cancelOutgoingRequest(request),
                          ),
                      ],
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

class _BulkActions extends StatelessWidget {
  const _BulkActions({
    required this.count,
    required this.controller,
  });

  final int count;
  final FriendsFeatureState controller;

  @override
  Widget build(BuildContext context) {
    return BulkRequestActions(
      onAcceptAll: () => confirmBulkAction(
        context,
        title: AppCopy.text('ui74b18739'),
        message: AppCopy.text('ui4ecbf2b9', [count.toString()]),
        action: controller.acceptAllIncomingRequests,
      ),
      onDeclineAll: () => confirmBulkAction(
        context,
        title: AppCopy.text('ui77e04f49'),
        message: AppCopy.text('uib763d4a9', [count.toString()]),
        action: controller.declineAllIncomingRequests,
      ),
    );
  }
}

class _IncomingRequestsCard extends StatelessWidget {
  const _IncomingRequestsCard({
    required this.incoming,
    required this.controller,
  });

  final List<FriendRequest> incoming;
  final FriendsFeatureState controller;

  @override
  Widget build(BuildContext context) {
    return FriendGroupCard(
      children: [
        for (final request in incoming)
          FriendRequestTile(
            request: request,
            onAccept: () => controller.acceptRequest(request),
            onReject: () => controller.rejectRequest(request),
            onBlock: () => controller.blockRequester(request),
          ),
      ],
    );
  }
}

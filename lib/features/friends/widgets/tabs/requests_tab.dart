import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/core/widgets/app_empty_state.dart';
import 'package:zap/features/friends/widgets/tiles/friend_request_tile.dart';
import 'package:zap/features/friends/widgets/tiles/outgoing_request_tile.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart'
    show ResponsiveContent, AppWidthSize, appWidthSizeFor, appContentMaxWidth;
import 'package:zap/core/theme/app_tokens.dart';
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
          child: AppEmptyState(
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
              child: LayoutBuilder(
                builder: (context, inner) {
                  // On medium/expanded windows, flow request cards into two
                  // columns (capped card width) instead of full-width rows.
                  final wide =
                      appWidthSizeFor(inner.maxWidth) != AppWidthSize.compact;
                  final cardWidth = wide ? _cardWidthFor(inner.maxWidth) : null;

                  List<Widget> requestCards(
                    int count,
                    Widget Function(int index) build,
                  ) {
                    final tiles = List.generate(count, build, growable: false);
                    if (cardWidth == null) return tiles;
                    return [
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: tiles
                            .map((tile) =>
                                SizedBox(width: cardWidth, child: tile))
                            .toList(),
                      ),
                    ];
                  }

                  return ListView(
                    padding: EdgeInsets.fromLTRB(
                      AppTokens.space20,
                      AppTokens.space12,
                      AppTokens.space20,
                      bottomPadding,
                    ),
                    children: [
                      if (incoming.isNotEmpty) ...[
                        SectionHeader(
                          title: AppCopy.text('ui5cf817d2'),
                          count: incoming.length,
                          trailing: PopupMenuButton<String>(
                            icon: const Icon(Icons.more_horiz_rounded),
                            tooltip: AppCopy.text('ui3171a39a'),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            onSelected: (val) {
                              if (val == 'accept_all') {
                                confirmBulkAction(
                                  context,
                                  title: AppCopy.text('ui74b18739'),
                                  message: AppCopy.text('ui4ecbf2b9',
                                      [(incoming.length).toString()]),
                                  action: controller.acceptAllIncomingRequests,
                                );
                              } else if (val == 'decline_all') {
                                confirmBulkAction(
                                  context,
                                  title: AppCopy.text('ui77e04f49'),
                                  message: AppCopy.text('uib763d4a9',
                                      [(incoming.length).toString()]),
                                  action: controller.declineAllIncomingRequests,
                                );
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'accept_all',
                                child: Text(AppCopy.text('uid0efcbee')),
                              ),
                              PopupMenuItem(
                                value: 'decline_all',
                                child: Text(AppCopy.text('ui60937e5e')),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...requestCards(
                          incoming.length,
                          (index) => FriendRequestTile(
                            request: incoming[index],
                            onAccept: () =>
                                controller.acceptRequest(incoming[index]),
                            onReject: () =>
                                controller.rejectRequest(incoming[index]),
                            onBlock: () =>
                                controller.blockRequester(incoming[index]),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (outgoing.isNotEmpty) ...[
                        SectionHeader(
                          title: AppCopy.text('uie28dfb9f'),
                          count: outgoing.length,
                        ),
                        const SizedBox(height: 10),
                        ...requestCards(
                          outgoing.length,
                          (index) => OutgoingRequestTile(
                            request: outgoing[index],
                            onCancel: () => controller
                                .cancelOutgoingRequest(outgoing[index]),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          );
        },
      );
    });
  }

  double _cardWidthFor(double listWidth) {
    // Two columns inside the ListView's horizontal padding, capped so cards
    // don't balloon at the expanded clamp.
    final avail = listWidth - AppTokens.space20 * 2;
    final half = (avail - 12) / 2;
    return half > 480 ? 480 : half;
  }
}

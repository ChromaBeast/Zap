import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_request_model.dart';
import 'package:zap/core/widgets/app_bottom_sheet.dart';
import 'package:zap/core/widgets/app_empty_state.dart';
import 'package:zap/features/friends/widgets/tiles/friend_request_tile.dart';
import 'package:zap/features/friends/widgets/tiles/friend_tile_components.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'request_bulk_actions.dart';

/// Opens incoming friend requests for accept, decline or block.
Future<void> showIncomingRequests(
  BuildContext context,
  FriendsFeatureState controller,
) {
  return AppBottomSheet.show<void>(
    context: context,
    title: AppCopy.text('uiFriendRequestsTitle'),
    isScrollControlled: true,
    child: IncomingRequestsList(controller: controller),
  );
}

/// Banner above the friends list while requests wait: "2 friend requests".
/// Hidden when there are none.
class IncomingRequestsBanner extends StatelessWidget {
  const IncomingRequestsBanner({
    super.key,
    required this.controller,
    this.padding = EdgeInsets.zero,
  });

  final FriendsFeatureState controller;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final count = controller.incomingRequests.length;
      if (count == 0) return const SizedBox.shrink();
      final dark = AppTokens.isDark(context);
      final accent = AppTokens.accentFor(context);
      final label = AppCopy.count(
          count, 'uiFriendRequestsCountOne', 'uiFriendRequestsCountOther');
      void open() => showIncomingRequests(context, controller);
      return Padding(
        padding: padding,
        // One button node for screen readers: the InkWell's own semantics
        // are excluded, so the tap action has to live here.
        child: Semantics(
          button: true,
          label: label,
          onTap: open,
          excludeSemantics: true,
          child: Material(
            color: AppTokens.brandFor(context)
                .withValues(alpha: dark ? 0.18 : 0.10),
            borderRadius: BorderRadius.circular(AppTokens.r16),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppTokens.r16),
              onTap: open,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.space16, vertical: 12),
                  child: Row(
                    children: [
                      Icon(LucideIcons.user_plus, size: 18, color: accent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          label,
                          style: AppTokens.label.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0,
                            color: AppTokens.textFor(context),
                          ),
                        ),
                      ),
                      Icon(LucideIcons.chevron_right, size: 18, color: accent),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

/// Incoming requests as one grouped card with Accept all / Decline all.
class IncomingRequestsList extends StatelessWidget {
  const IncomingRequestsList({super.key, required this.controller});

  final FriendsFeatureState controller;

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final List<FriendRequest> incoming = controller.incomingRequests;
      if (incoming.isEmpty) {
        return AppEmptyState(
          icon: const FriendEmptyIcon(icon: LucideIcons.inbox),
          headline: AppCopy.text('uiNoPendingRequests'),
          subtext: AppCopy.text('uiNoPendingRequestsBody'),
        );
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: _BulkActions(controller: controller),
          ),
          const SizedBox(height: AppTokens.space8),
          FriendGroupCard(
            children: [
              for (final request in incoming)
                FriendRequestTile(
                  request: request,
                  onAccept: () => controller.acceptRequest(request),
                  onReject: () => controller.rejectRequest(request),
                  onBlock: () => controller.blockRequester(request),
                ),
            ],
          ),
        ],
      );
    });
  }
}

class _BulkActions extends StatelessWidget {
  const _BulkActions({required this.controller});

  final FriendsFeatureState controller;

  @override
  Widget build(BuildContext context) {
    return BulkRequestActions(
      onAcceptAll: () => _confirm(
        context,
        title: AppCopy.text('ui74b18739'),
        message: (count) => AppCopy.text('ui4ecbf2b9', [count]),
        action: controller.acceptAllIncomingRequests,
      ),
      onDeclineAll: () => _confirm(
        context,
        title: AppCopy.text('ui77e04f49'),
        message: (count) => AppCopy.text('uib763d4a9', [count]),
        action: controller.declineAllIncomingRequests,
      ),
    );
  }

  /// Fixes the requests at the moment of the tap, so the dialog's count and
  /// the action cover the same ones.
  Future<void> _confirm(
    BuildContext context, {
    required String title,
    required String Function(String count) message,
    required Future<void> Function(List<FriendRequest>) action,
  }) {
    final reviewed = controller.incomingRequests.toList(growable: false);
    return confirmBulkAction(
      context,
      title: title,
      message: message(reviewed.length.toString()),
      action: () => action(reviewed),
    );
  }
}

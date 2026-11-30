import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_page_header.dart';
import 'package:zap/core/widgets/app_tab_bar.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/shared/state/zap.dart';

/// Title, subtitle, trailing action and the segmented Friends / Received /
/// Sent tabs.
class FriendsHeader extends StatelessWidget {
  const FriendsHeader({
    super.key,
    required this.controller,
    this.leading,
    this.action,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 0),
    this.compactTitle = false,
  });

  final FriendsFeatureState controller;
  final Widget? leading;
  final Widget? action;
  final EdgeInsetsGeometry padding;

  /// Desktop list pane uses a 22px title; mobile uses 28px.
  final bool compactTitle;

  @override
  Widget build(BuildContext context) {
    return AppPageHeader(
      title: AppCopy.text('ui63cc7b7a'),
      subtitle: AppCopy.text('ui65720d51'),
      padding: padding,
      leading: leading,
      titleStyle: AppTokens.displayMd.copyWith(
        fontSize: compactTitle ? 22 : 28,
        letterSpacing: -0.5,
        color: AppTokens.textFor(context),
      ),
      subtitleStyle: AppTokens.bodyMd.copyWith(
        fontSize: compactTitle ? 13 : 14,
        color: AppTokens.mutedTextFor(context),
      ),
      actions: [if (action != null) action!],
      bottomSpacing: 16,
      bottom: AppSignalBuilder(() {
        final incoming = controller.incomingRequests.length;
        final outgoing = controller.outgoingRequests.length;
        return AppTabBar(
          tabs: [
            AppCopy.text('ui63cc7b7a'),
            AppCopy.text('ui5cf817d2'),
            AppCopy.text('uie28dfb9f'),
          ],
          counts: [
            AppTabCount(controller.friends.length),
            AppTabCount(incoming, alert: incoming > 0),
            AppTabCount(outgoing),
          ],
        );
      }),
    );
  }
}

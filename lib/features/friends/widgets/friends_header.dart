import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_page_header.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/widgets/requests/incoming_requests.dart';

/// Title, trailing action and, while requests wait, the incoming requests
/// banner.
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
      padding: padding,
      leading: leading,
      titleStyle: AppTokens.displayMd.copyWith(
        fontSize: compactTitle ? 22 : 28,
        letterSpacing: -0.5,
        color: AppTokens.textFor(context),
      ),
      actions: [if (action != null) action!],
      bottomSpacing: 0,
      bottom: IncomingRequestsBanner(
        controller: controller,
        padding: const EdgeInsets.only(top: AppTokens.space16),
      ),
    );
  }
}

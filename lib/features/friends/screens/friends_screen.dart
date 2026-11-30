import 'package:zap/core/theme/app_directional_icons.dart';
import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/screens/friends_split_view.dart';
import 'package:zap/features/friends/widgets/friends_header.dart';
import 'package:zap/features/friends/widgets/tabs/friends_tab.dart';
import 'package:zap/features/friends/widgets/tabs/requests_tab.dart';
import 'package:zap/features/friends/widgets/tiles/friend_tile_components.dart';
import 'package:zap/core/widgets/app_page_header.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';

/// Below this width Friends is a single column; at or above it, a list +
/// detail split with Find people as a dialog.
const double friendsSplitBreakpoint = 840;

class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Pre-warm TURN credentials while the user browses their friends list.
    // The 5-minute manager cache makes this idempotent — if TURN is already
    // warm the call returns in ~1ms with no network activity.
    if (Zap.isRegistered<WebRTCManager>()) {
      unawaited(
        Zap.find<WebRTCManager>().prewarmConnectionResources().catchError(
              (e) => Zap.log('FriendsScreen: TURN pre-warm failed: $e'),
            ),
      );
    }
    final controller = Zap.find<FriendsFeatureState>();
    final canPop = Navigator.of(context).canPop();
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final contentBottomPadding = 120.0 + bottomInset;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppTokens.backgroundFor(context),
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= friendsSplitBreakpoint) {
                return FriendsSplitView(controller: controller);
              }
              return Column(
                children: [
                  ResponsiveContent(
                    padding: EdgeInsets.zero,
                    child: FriendsHeader(
                      controller: controller,
                      leading: canPop
                          ? AppPageHeaderButton(
                              icon: AppDirectionalIcons.arrowLeft,
                              onPressed: Zap.back,
                            )
                          : null,
                      action: FriendIconButton(
                        icon: LucideIcons.user_plus,
                        tooltip: AppCopy.text('uif955511d'),
                        filled: true,
                        onPressed: () => Zap.toNamed(AppRoutes.addFriend),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ResponsiveContent(
                      padding: EdgeInsets.zero,
                      child: TabBarView(
                        children: [
                          FriendsTab(
                            controller: controller,
                            bottomPadding: contentBottomPadding,
                          ),
                          RequestsTab(
                            controller: controller,
                            bottomPadding: contentBottomPadding,
                            showOutgoing: false,
                          ),
                          RequestsTab(
                            controller: controller,
                            bottomPadding: contentBottomPadding,
                            showIncoming: false,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

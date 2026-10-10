import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/widgets/tabs/friends_tab.dart';
import 'package:zap/features/friends/widgets/tabs/requests_tab.dart';
import 'package:zap/core/widgets/app_page_header.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';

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
    final theme = Theme.of(context);
    final canPop = Navigator.of(context).canPop();
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final navClearance = 80.0 + bottomInset;
    final contentBottomPadding = 180.0 + bottomInset;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: AppScreenBackground(
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                ResponsiveContent(
                  padding: EdgeInsets.zero,
                  child: AppPageHeader(
                    title: AppCopy.text('ui63cc7b7a'),
                    subtitle: AppCopy.text('ui65720d51'),
                    leading: canPop
                        ? AppPageHeaderButton(
                            icon: LucideIcons.arrow_left,
                            onPressed: Zap.back,
                          )
                        : null,
                    bottom: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: theme.cardColor.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: theme.dividerColor.withValues(alpha: 0.15),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 20,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: TabBar(
                            dividerColor: Colors.transparent,
                            indicator: BoxDecoration(
                              color: theme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: theme.colorScheme.primary
                                      .withValues(alpha: 0.35),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            indicatorSize: TabBarIndicatorSize.tab,
                            labelColor: Colors.white,
                            unselectedLabelColor: theme.colorScheme.onSurface
                                .withValues(alpha: 0.62),
                            labelStyle: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            tabs: const [
                              Tab(text: 'Friends'),
                              Tab(text: 'Requests'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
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
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        floatingActionButton: Builder(
          builder: (context) {
            final width = MediaQuery.sizeOf(context).width;
            return SizedBox(
              width: appContentMaxWidthFor(width),
              child: Padding(
                padding: EdgeInsets.only(bottom: navClearance),
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: _GlowingAddFriendFab(
                    onTap: () => Zap.toNamed(AppRoutes.addFriend),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GlowingAddFriendFab extends StatelessWidget {
  final VoidCallback onTap;

  const _GlowingAddFriendFab({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: primary,
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.4),
            blurRadius: 18,
            offset: const Offset(0, 8),
            spreadRadius: -2,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.person_add_alt_1_rounded,
                    color: Colors.white, size: 20),
                SizedBox(width: 10),
                Text(
                  AppCopy.text('uif955511d'),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

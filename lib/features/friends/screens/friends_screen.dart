import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/widgets/tabs/friends_tab.dart';
import 'package:zap/features/friends/widgets/tabs/requests_tab.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/shared/widgets/surfaces/custom_app_bar.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Zap.find<FriendsFeatureState>();
    final theme = Theme.of(context);
    final canPop = Navigator.of(context).canPop();
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final navClearance = 96.0 + bottomInset;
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
                  child: CustomAppBar(
                    title: 'Friends',
                    subtitle: 'Manage your connections and requests',
                    leading: canPop
                        ? CustomAppBarButton(
                            icon: Icons.arrow_back_ios_new_rounded,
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
                              gradient: LinearGradient(
                                colors: [
                                  theme.colorScheme.primary,
                                  theme.colorScheme.secondary,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: theme.colorScheme.primary.withValues(alpha: 0.35),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            indicatorSize: TabBarIndicatorSize.tab,
                            labelColor: Colors.white,
                            unselectedLabelColor:
                                theme.colorScheme.onSurface.withValues(alpha: 0.62),
                            labelStyle: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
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
        gradient: LinearGradient(
          colors: [
            primary,
            theme.colorScheme.secondary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.4),
            blurRadius: 18,
            offset: const Offset(0, 8),
            spreadRadius: -2,
          ),
          BoxShadow(
            color: theme.colorScheme.secondary.withValues(alpha: 0.25),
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
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.person_add_alt_1_rounded, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Text(
                  'Find People',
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

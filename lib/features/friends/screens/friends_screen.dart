import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/app/theme/app_theme.dart';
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
                    bottom: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: theme.cardColor.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: theme.dividerColor.withValues(alpha: 0.8),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 20,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: TabBar(
                        dividerColor: Colors.transparent,
                        indicator: BoxDecoration(
                          color: AppTheme.primaryColor,
                          borderRadius: BorderRadius.circular(18),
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
                  child: FloatingActionButton.extended(
                    onPressed: () => Zap.toNamed(AppRoutes.addFriend),
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text('Find People'),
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

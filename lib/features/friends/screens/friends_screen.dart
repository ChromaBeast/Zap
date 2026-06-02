import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/widgets/tabs/friends_tab.dart';
import 'package:zap/features/friends/widgets/tabs/requests_tab.dart';
import 'package:zap/core/widgets/zap_app_bar.dart';
import 'package:zap/core/widgets/zap_badge.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';

class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Zap.find<FriendsFeatureState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkSurfaceAlt : AppColors.surfaceAlt;

    return AppSignalBuilder(() {
      final incomingCount = controller.incomingRequests.length;

      return DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: bg,
          appBar: ZapAppBar(
            titleText: 'Friends',
            actions: [
              IconButton(
                icon: const Icon(LucideIcons.userPlus),
                onPressed: () => Zap.toNamed(AppRoutes.addFriend),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                // Custom Tab Bar (Pill style)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.radiusFull),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                    ),
                  ),
                  child: TabBar(
                    dividerColor: Colors.transparent,
                    indicator: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppRadius.radiusFull),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: Colors.white,
                    unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    labelStyle: AppTextStyles.labelLarge,
                    tabs: [
                      const Tab(text: 'Friends'),
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Requests'),
                            if (incomingCount > 0) ...[
                              const SizedBox(width: AppSpacing.xs),
                              ZapBadge(
                                count: incomingCount,
                                color: AppColors.primary,
                                child: const SizedBox(width: 8),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      FriendsTab(controller: controller),
                      RequestsTab(controller: controller),
                    ],
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => Zap.toNamed(AppRoutes.addFriend),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.radiusFull),
            ),
            child: const Icon(LucideIcons.plus),
          ),
        ),
      );
    });
  }
}

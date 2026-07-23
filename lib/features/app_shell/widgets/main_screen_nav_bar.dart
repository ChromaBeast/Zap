import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/app_shell/models/nav_badge_state.dart';

class MainScreenNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onQuickActions;
  final NavBadgeState badges;

  const MainScreenNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.onQuickActions,
    required this.badges,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final cardColor = AppTokens.cardFor(context);
    final borderColor = AppTokens.borderFor(context);
    final activeColor = AppTokens.signalBlue;
    final inactiveColor = AppTokens.mutedTextFor(context);

    final items = [
      (
        icon: LucideIcons.house,
        label: 'Home',
        count: badges.attentionTransfers,
      ),
      (
        icon: LucideIcons.users,
        label: 'Friends',
        count: badges.friendsTabBadge,
      ),
      (
        icon: LucideIcons.history,
        label: 'History',
        count: badges.historyTabBadge,
      ),
    ];

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(
        AppTokens.space16,
        0,
        AppTokens.space16,
        AppTokens.space16,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.radiusXl),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                height: 54,
                decoration: BoxDecoration(
                  color: cardColor.withValues(alpha: isDark ? 0.75 : 0.90),
                  borderRadius: BorderRadius.circular(AppTokens.radiusXl),
                  border: Border.all(
                    color: borderColor.withValues(alpha: isDark ? 0.3 : 0.6),
                  ),
                  boxShadow: AppTokens.shadowSm,
                ),
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.space8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(items.length, (index) {
                    final item = items[index];
                    final isSelected = selectedIndex == index;

                    return GestureDetector(
                      onTap: () => onTabSelected(index),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTokens.space4,
                        ),
                        child: AnimatedContainer(
                          duration: AppMotion.quick,
                          curve: AppMotion.ease,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTokens.space12,
                            vertical: AppTokens.space8,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              AppTokens.radiusFull,
                            ),
                            color: isSelected
                                ? activeColor.withValues(
                                    alpha: isDark ? 0.20 : 0.12,
                                  )
                                : Colors.transparent,
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _NavBarBadgeIcon(
                                icon: item.icon,
                                count: item.count,
                                color: isSelected ? activeColor : inactiveColor,
                              ),
                              if (isSelected) ...[
                                const SizedBox(width: AppTokens.space4),
                                Text(
                                  item.label,
                                  style: AppTokens.label.copyWith(
                                    color: activeColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          GestureDetector(
            onTap: onQuickActions,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppTokens.radiusFull),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: activeColor,
                    shape: BoxShape.circle,
                    boxShadow: AppTokens.glow(activeColor, 16),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    LucideIcons.ellipsis,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavBarBadgeIcon extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color color;

  const _NavBarBadgeIcon({
    required this.icon,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, color: color, size: 20);
    if (count <= 0) return iconWidget;

    final label = count > 99 ? '99+' : '$count';
    return Badge(
      label: Text(label),
      alignment: Alignment.topRight,
      child: iconWidget,
    );
  }
}

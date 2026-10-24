import 'package:zap/l10n/app_copy.dart';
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
    final cardColor = isDark
        ? const Color(0xFF161B22).withValues(alpha: 0.70)
        : Colors.white.withValues(alpha: 0.85);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    final items = [
      (
        icon: LucideIcons.house,
        label: AppCopy.text('ui52f50eae'),
        count: badges.attentionTransfers,
      ),
      (
        icon: LucideIcons.users,
        label: AppCopy.text('ui63cc7b7a'),
        count: badges.friendsTabBadge,
      ),
      (
        icon: LucideIcons.rotate_ccw_clock,
        label: AppCopy.text('ui7d96597f'),
        count: badges.historyTabBadge,
      ),
    ];

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.r28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                height: 60,
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(AppTokens.r28),
                  border: Border.all(color: borderColor),
                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(items.length, (index) {
                    final item = items[index];
                    final isSelected = selectedIndex == index;

                    return _NavBarItemButton(
                      icon: item.icon,
                      label: item.label,
                      count: item.count,
                      isSelected: isSelected,
                      isDark: isDark,
                      onTap: () => onTabSelected(index),
                    );
                  }),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _NavBarQuickActionButton(
            onTap: onQuickActions,
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

class _NavBarItemButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _NavBarItemButton({
    required this.icon,
    required this.label,
    required this.count,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeBg = isDark
        ? const Color(0xFF2D3748).withValues(alpha: 0.85)
        : AppTokens.signalBlue.withValues(alpha: 0.12);
    final activeIconColor = isDark ? Colors.white : AppTokens.signalBlue;
    final inactiveIconColor = isDark
        ? Colors.white.withValues(alpha: 0.45)
        : Colors.black.withValues(alpha: 0.45);

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AnimatedContainer(
            duration: AppMotion.quick,
            curve: AppMotion.ease,
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? activeBg : Colors.transparent,
            ),
            alignment: Alignment.center,
            child: _NavBarBadge(
              count: count,
              child: Icon(
                icon,
                color: isSelected ? activeIconColor : inactiveIconColor,
                size: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarQuickActionButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool isDark;

  const _NavBarQuickActionButton({
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppCopy.text('uie9ec213f'),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.r28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppTokens.signalBlue.withValues(alpha: 0.90),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTokens.signalBlue
                        .withValues(alpha: isDark ? 0.35 : 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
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
    );
  }
}

class _NavBarBadge extends StatelessWidget {
  final int count;
  final Widget child;

  const _NavBarBadge({
    required this.count,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return child;

    final label = count > 99 ? '99+' : '$count';
    return Badge(
      label: Text(label),
      alignment: Alignment.topRight,
      child: child,
    );
  }
}

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/app_shell/models/nav_badge_state.dart';
import 'package:zap/features/app_shell/widgets/main_screen_destinations.dart';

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
        ? AppTokens.surfaceDark.withValues(alpha: 0.80)
        : AppTokens.bg.withValues(alpha: 0.88);
    final items = mainScreenDestinations(badges);

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(
          AppTokens.space16, 0, AppTokens.space16, AppTokens.space16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.r28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                height: 64,
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(AppTokens.r28),
                  border: Border.all(color: AppTokens.borderFor(context)),
                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: AppTokens.space8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(items.length, (index) {
                    final item = items[index];
                    return _NavBarItemButton(
                      icon: item.icon,
                      label: item.label,
                      count: item.count,
                      isSelected: selectedIndex == index,
                      onTap: () => onTabSelected(index),
                    );
                  }),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          _NavBarShareButton(onTap: onQuickActions, isDark: isDark),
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
  final VoidCallback onTap;

  const _NavBarItemButton({
    required this.icon,
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? (AppTokens.isDark(context)
            ? AppTokens.inkPrimaryDk
            : AppTokens.signalBlue)
        : AppTokens.mutedTextFor(context);

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 68,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: AppMotion.quick,
                curve: AppMotion.ease,
                width: 48,
                height: 28,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTokens.rFull),
                  color: isSelected
                      ? AppTokens.signalBlue.withValues(alpha: 0.16)
                      : Colors.transparent,
                ),
                alignment: Alignment.center,
                child: _NavBarBadge(
                  count: count,
                  child: Icon(icon, color: color, size: 20),
                ),
              ),
              const SizedBox(height: AppTokens.space4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTokens.label.copyWith(
                  color: color,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBarShareButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool isDark;

  const _NavBarShareButton({
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: mainScreenShareLabel,
      child: Semantics(
        button: true,
        label: mainScreenShareLabel,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppTokens.signalBlue,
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
            child: const Icon(LucideIcons.plus, color: Colors.white, size: 26),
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

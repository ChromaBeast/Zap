import 'package:zap/l10n/app_copy.dart';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/app_shell/models/nav_badge_state.dart';

/// Desktop side navigation (>= expanded breakpoint) mirroring
/// [MainScreenNavBar]. Destination icons/labels/badge sources are duplicated
/// below on purpose — `main_screen_nav_bar.dart` is the source of truth; keep
/// them in sync.
class MainScreenNavRail extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback? onQuickActions;
  final NavBadgeState badges;

  const MainScreenNavRail({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
    this.onQuickActions,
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

    // Mirrors MainScreenNavBar's items — keep in sync.
    final destinations = [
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
      minimum: const EdgeInsets.fromLTRB(16, 16, 0, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.r24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            width: 88,
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(AppTokens.r24),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: onTabSelected,
              labelType: NavigationRailLabelType.all,
              groupAlignment: -1,
              backgroundColor: Colors.transparent,
              useIndicator: true,
              selectedIconTheme: IconThemeData(
                color: isDark ? Colors.white : AppTokens.signalBlue,
              ),
              unselectedIconTheme: IconThemeData(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.45)
                    : Colors.black.withValues(alpha: 0.45),
              ),
              selectedLabelTextStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppTokens.signalBlue,
              ),
              unselectedLabelTextStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.45)
                    : Colors.black.withValues(alpha: 0.45),
              ),
              destinations: [
                for (final destination in destinations)
                  NavigationRailDestination(
                    icon: _destinationIcon(destination, selected: false),
                    selectedIcon: _destinationIcon(destination, selected: true),
                    label: Text(destination.label),
                    indicatorColor: isDark
                        ? const Color(0xFF2D3748).withValues(alpha: 0.85)
                        : AppTokens.signalBlue.withValues(alpha: 0.12),
                  ),
              ],
              trailing: _QuickActionButton(
                onTap: onQuickActions,
                isDark: isDark,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _badgeLabel(int count) => count > 99 ? '99+' : '$count';

Widget _destinationIcon(
  ({IconData icon, String label, int count}) destination, {
  required bool selected,
}) {
  final icon = Icon(destination.icon, size: 22);
  if (destination.count <= 0) return icon;
  return Badge(label: Text(_badgeLabel(destination.count)), child: icon);
}

class _QuickActionButton extends StatelessWidget {
  final VoidCallback? onTap;
  final bool isDark;

  const _QuickActionButton({this.onTap, required this.isDark});

  @override
  Widget build(BuildContext context) {
    if (onTap == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Semantics(
        button: true,
        label: AppCopy.text('uie9ec213f'),
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: 48,
            height: 48,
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
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}

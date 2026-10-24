import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/app_shell/models/nav_badge_state.dart';
import 'package:zap/l10n/app_copy.dart';

/// Desktop destinations mirror MainScreenNavBar, including badge sources.
class MainScreenNavRail extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback? onQuickActions;
  final NavBadgeState badges;
  final bool expanded;
  final VoidCallback onToggleExpanded;

  const MainScreenNavRail({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
    this.onQuickActions,
    required this.badges,
    required this.expanded,
    required this.onToggleExpanded,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final destinations = [
      (
        icon: LucideIcons.house,
        label: AppCopy.text('ui52f50eae'),
        count: badges.attentionTransfers
      ),
      (
        icon: LucideIcons.users,
        label: AppCopy.text('ui63cc7b7a'),
        count: badges.friendsTabBadge
      ),
      (
        icon: LucideIcons.rotate_ccw_clock,
        label: AppCopy.text('ui7d96597f'),
        count: badges.historyTabBadge
      ),
    ];
    final foreground = Theme.of(context).colorScheme.onSurface;
    final isWindows = Theme.of(context).platform == TargetPlatform.windows;
    final rightInset = isWindows ? AppTokens.space8 : 0.0;
    return SafeArea(
      minimum: EdgeInsets.fromLTRB(16, 16, rightInset, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.r24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF161B22).withValues(alpha: 0.70)
                  : Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(AppTokens.r24),
              border: Border.all(color: foreground.withValues(alpha: 0.08)),
            ),
            child: NavigationRail(
              extended: expanded,
              minWidth: 72,
              minExtendedWidth: 224,
              selectedIndex: selectedIndex,
              onDestinationSelected: onTabSelected,
              labelType: NavigationRailLabelType.none,
              scrollable: true,
              groupAlignment: -1,
              backgroundColor: Colors.transparent,
              useIndicator: true,
              leading: SizedBox(
                width: expanded ? 208 : 56,
                child: Row(
                  children: [
                    if (expanded) ...[
                      const SizedBox(width: 16),
                      Expanded(
                          child: Text('Zap',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700))),
                    ],
                    IconButton(
                      tooltip: AppCopy.text(
                          expanded ? 'uiSidebarCollapse' : 'uiSidebarExpand'),
                      onPressed: onToggleExpanded,
                      icon: Icon(expanded ? Icons.menu_open : Icons.menu),
                    ),
                  ],
                ),
              ),
              selectedIconTheme: IconThemeData(
                color: isDark ? Colors.white : AppTokens.signalBlue,
              ),
              unselectedIconTheme: IconThemeData(
                color: foreground.withValues(alpha: 0.65),
              ),
              selectedLabelTextStyle: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppTokens.signalBlue,
              ),
              unselectedLabelTextStyle: TextStyle(
                fontSize: 14,
                color: foreground.withValues(alpha: 0.65),
              ),
              destinations: [
                for (final destination in destinations)
                  NavigationRailDestination(
                    icon: _destinationIcon(destination),
                    selectedIcon: _destinationIcon(destination),
                    label: Text(destination.label,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    indicatorColor: isDark
                        ? const Color(0xFF2D3748).withValues(alpha: 0.85)
                        : AppTokens.signalBlue.withValues(alpha: 0.12),
                  ),
              ],
              trailing: onQuickActions == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: expanded
                          ? TextButton.icon(
                              onPressed: onQuickActions,
                              icon: const Icon(LucideIcons.ellipsis),
                              label: Text(AppCopy.text('uie9ec213f'),
                                  maxLines: 1, overflow: TextOverflow.ellipsis),
                            )
                          : IconButton.filled(
                              tooltip: AppCopy.text('uie9ec213f'),
                              onPressed: onQuickActions,
                              icon: const Icon(LucideIcons.ellipsis),
                            ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _destinationIcon(
    ({IconData icon, String label, int count}) destination) {
  final icon = Icon(destination.icon, size: 22);
  if (destination.count <= 0) return icon;
  return Badge(
    label: Text(destination.count > 99 ? '99+' : '${destination.count}'),
    child: icon,
  );
}

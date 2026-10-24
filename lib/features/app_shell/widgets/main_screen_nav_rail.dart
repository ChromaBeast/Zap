import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/app_shell/models/nav_badge_state.dart';
import 'package:zap/l10n/app_copy.dart';

/// Native flush desktop sidebar for macOS and Windows.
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
    final foreground = Theme.of(context).colorScheme.onSurface;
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

    final borderColor = foreground.withValues(alpha: isDark ? 0.08 : 0.07);
    final sidebarBg = isDark
        ? const Color(0xFF14171E)
        : const Color(0xFFF7F8FA);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: sidebarBg,
        border: Border(
          right: BorderSide(color: borderColor, width: 1.0),
        ),
      ),
      child: NavigationRail(
        extended: expanded,
        minWidth: 68,
        minExtendedWidth: 232,
        selectedIndex: selectedIndex,
        onDestinationSelected: onTabSelected,
        labelType: NavigationRailLabelType.none,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.r8),
        ),
        indicatorColor: isDark
            ? AppTokens.signalBlue.withValues(alpha: 0.16)
            : AppTokens.signalBlue.withValues(alpha: 0.12),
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
                  child: Text(
                    'Zap',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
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
        selectedIconTheme: const IconThemeData(
          color: AppTokens.signalBlue,
          size: 20,
        ),
        unselectedIconTheme: IconThemeData(
          color: isDark ? AppTokens.inkSecDk : AppTokens.inkSecondary,
          size: 20,
        ),
        selectedLabelTextStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDark ? AppTokens.inkPrimaryDk : AppTokens.signalBlue,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: isDark ? AppTokens.inkSecDk : AppTokens.inkSecondary,
        ),
        destinations: [
          for (final destination in destinations)
            NavigationRailDestination(
              icon: _destinationIcon(destination),
              selectedIcon: _destinationIcon(destination),
              label: Text(
                destination.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        trailing: onQuickActions == null
            ? null
            : Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: expanded
                    ? SizedBox(
                        width: 212,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppTokens.r8),
                            ),
                          ),
                          onPressed: onQuickActions,
                          icon: const Icon(LucideIcons.ellipsis, size: 18),
                          label: Text(
                            AppCopy.text('uie9ec213f'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isDark
                                  ? AppTokens.inkSecDk
                                  : AppTokens.inkSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      )
                    : IconButton(
                        tooltip: AppCopy.text('uie9ec213f'),
                        onPressed: onQuickActions,
                        icon: const Icon(LucideIcons.ellipsis, size: 18),
                      ),
              ),
      ),
    );
  }
}

Widget _destinationIcon(
    ({IconData icon, String label, int count}) destination) {
  final icon = Icon(destination.icon, size: 20);
  if (destination.count <= 0) return icon;
  return Badge(
    label: Text(destination.count > 99 ? '99+' : '${destination.count}'),
    child: icon,
  );
}

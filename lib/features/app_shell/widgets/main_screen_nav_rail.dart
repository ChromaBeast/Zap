import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/app_shell/models/nav_badge_state.dart';
import 'package:zap/features/app_shell/widgets/main_screen_destinations.dart';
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
    final destinations = mainScreenDestinations(badges);

    final borderColor = foreground.withValues(alpha: isDark ? 0.08 : 0.07);
    final sidebarBg = isDark ? AppTokens.surfaceDark : AppTokens.surface;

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
                icon: Icon(expanded
                    ? LucideIcons.panel_left_close
                    : LucideIcons.panel_left_open),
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
        selectedLabelTextStyle: AppTokens.titleMd.copyWith(
          color: isDark ? AppTokens.inkPrimaryDk : AppTokens.signalBlue,
        ),
        unselectedLabelTextStyle: AppTokens.titleMd.copyWith(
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
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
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
                          icon: const Icon(LucideIcons.plus, size: 18),
                          label: Text(
                            mainScreenShareLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                    : IconButton.filled(
                        tooltip: mainScreenShareLabel,
                        onPressed: onQuickActions,
                        icon: const Icon(LucideIcons.plus, size: 18),
                      ),
              ),
      ),
    );
  }
}

Widget _destinationIcon(MainScreenDestination destination) {
  final icon = Icon(destination.icon, size: 20);
  if (destination.count <= 0) return icon;
  return Badge(
    label: Text(destination.count > 99 ? '99+' : '${destination.count}'),
    child: icon,
  );
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/app_shell/models/nav_badge_state.dart';
import 'package:zap/features/app_shell/widgets/main_screen_destinations.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/utils/asset_directory.dart';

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
    final destinations = mainScreenDestinations(badges);
    final scheme = Theme.of(context).colorScheme;
    final accent = scheme.onTertiaryContainer;

    // Design: surface sidebar, hairline right border, logo + wordmark header,
    // 12-radius golden Accent indicator with Dark ink on the active item, ink
    // inactive labels. Matches the bottom navigation bar.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        border: Border(
          right: BorderSide(color: AppTokens.subtleBorderFor(context)),
        ),
      ),
      child: NavigationRail(
        extended: expanded,
        minWidth: 80,
        minExtendedWidth: 248,
        selectedIndex: selectedIndex,
        onDestinationSelected: onTabSelected,
        labelType: NavigationRailLabelType.none,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.r12),
        ),
        indicatorColor: scheme.tertiaryContainer,
        scrollable: true,
        groupAlignment: -1,
        backgroundColor: Colors.transparent,
        useIndicator: true,
        leading: _NavRailHeader(
          expanded: expanded,
          onToggleExpanded: onToggleExpanded,
        ),
        selectedIconTheme: IconThemeData(color: accent, size: 20),
        unselectedIconTheme: IconThemeData(
          color: AppTokens.mutedTextFor(context),
          size: 20,
        ),
        // The label sits beside the indicator on the card, so it takes body
        // ink rather than the indicator's Dark ink.
        selectedLabelTextStyle:
            AppTokens.titleMd.copyWith(color: AppTokens.textFor(context)),
        unselectedLabelTextStyle: AppTokens.body.copyWith(
          color: AppTokens.textFor(context),
        ),
        destinations: [
          for (final destination in destinations)
            NavigationRailDestination(
              icon: _destinationIcon(destination, tooltip: !expanded),
              selectedIcon: _destinationIcon(destination, tooltip: !expanded),
              label: Semantics(
                // The badge is hidden from screen readers, so the count goes
                // in the label (same wording as the bottom nav bar).
                label: destination.count > 0
                    ? AppCopy.text('uiNavItemWithCount',
                        [destination.label, '${destination.count}'])
                    : destination.label,
                excludeSemantics: true,
                child: Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
        ],
        trailing: onQuickActions == null
            ? null
            : _NavRailShareAction(
                expanded: expanded,
                onQuickActions: onQuickActions,
              ),
      ),
    );
  }
}

Widget _destinationIcon(MainScreenDestination destination,
    {required bool tooltip}) {
  final icon = Icon(destination.icon, size: 20);
  final Widget visual = destination.count <= 0
      ? icon
      : ExcludeSemantics(
          child: Badge(
            label:
                Text(destination.count > 99 ? '99+' : '${destination.count}'),
            child: icon,
          ),
        );
  // Collapsed rail shows icons only: give sighted mouse/keyboard users the name.
  if (!tooltip) return visual;
  return Tooltip(
    message: destination.label,
    excludeFromSemantics: true,
    child: visual,
  );
}

class _NavRailShareAction extends StatelessWidget {
  const _NavRailShareAction({
    required this.expanded,
    required this.onQuickActions,
  });

  final bool expanded;
  final void Function()? onQuickActions;

  @override
  Widget build(BuildContext context) {
    return Padding(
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
                    borderRadius: BorderRadius.circular(AppTokens.r12),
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
    );
  }
}

class _NavRailHeader extends StatelessWidget {
  const _NavRailHeader({
    required this.expanded,
    required this.onToggleExpanded,
  });

  final bool expanded;
  final void Function() onToggleExpanded;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: SizedBox(
        width: expanded ? 224 : 56,
        child: Row(
          mainAxisAlignment:
              expanded ? MainAxisAlignment.start : MainAxisAlignment.center,
          children: [
            if (expanded) ...[
              const SizedBox(width: 8),
              Image.asset(AssetDirectory.logoTransparent,
                  width: 36, height: 36, excludeFromSemantics: true),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Zap',
                  style: AppTokens.titleLg.copyWith(
                    color: AppTokens.textFor(context),
                  ),
                ),
              ),
            ],
            IconButton(
              tooltip: AppCopy.text(
                  expanded ? 'uiSidebarCollapse' : 'uiSidebarExpand'),
              onPressed: onToggleExpanded,
              icon: expanded
                  ? const Icon(LucideIcons.panel_left_close, size: 20)
                  : Image.asset(AssetDirectory.logoTransparent,
                      width: 36, height: 36, excludeFromSemantics: true),
            ),
          ],
        ),
      ),
    );
  }
}

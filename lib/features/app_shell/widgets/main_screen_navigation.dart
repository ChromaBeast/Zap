import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/app_shell/models/nav_badge_state.dart';
import 'package:zap/core/theme/desktop_platform.dart';
import 'package:zap/features/app_shell/widgets/desktop_tab_shortcuts.dart';
import 'package:zap/features/app_shell/widgets/main_screen_nav_bar.dart';
import 'package:zap/features/app_shell/widgets/main_screen_nav_rail.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

/// Keeps desktop navigation available in smaller windows and remembers its size.
class MainScreenNavigation extends StatefulWidget {
  const MainScreenNavigation({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.onQuickActions,
    required this.badges,
    required this.child,
    this.storage,
    this.bottomAccessory,
  });

  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onQuickActions;
  final NavBadgeState badges;
  final Widget child;
  final GetStorage? storage;

  /// Docked above the phone nav bar, or at the bottom of the desktop window.
  final Widget? bottomAccessory;

  @override
  State<MainScreenNavigation> createState() => _MainScreenNavigationState();
}

class _MainScreenNavigationState extends State<MainScreenNavigation> {
  late final GetStorage _storage = widget.storage ?? GetStorage();
  late bool _expanded = _storage.read<bool>('desktop_sidebar_expanded') ?? true;

  void _toggleSidebar() {
    setState(() => _expanded = !_expanded);
    unawaited(_storage.write('desktop_sidebar_expanded', _expanded));
  }

  Widget _viewport() {
    return LayoutBuilder(builder: (context, content) {
      // Grids and split panes must measure the space beside the rail,
      // rather than treating the whole window as available content.
      final media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(
          size: Size(content.maxWidth, media.size.height),
        ),
        child: widget.child,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    final desktop = platform == TargetPlatform.macOS ||
        platform == TargetPlatform.windows ||
        platform == TargetPlatform.linux;
    return LayoutBuilder(builder: (context, constraints) {
      final sideNavigation =
          constraints.maxWidth >= (desktop ? 600 : appExpandedWidth);
      // On desktop the strip lives beside the sidebar, not under it.
      final dockInContent =
          sideNavigation && isDesktopTarget && widget.bottomAccessory != null;
      return DesktopTabShortcuts(
        onTabSelected: widget.onTabSelected,
        child: Scaffold(
          extendBody: !sideNavigation,
          body: Row(children: [
            if (sideNavigation)
              MainScreenNavRail(
                selectedIndex: widget.selectedIndex,
                onTabSelected: widget.onTabSelected,
                onQuickActions: widget.onQuickActions,
                badges: widget.badges,
                expanded: _expanded,
                onToggleExpanded: _toggleSidebar,
              ),
            Expanded(
              key: const ValueKey('main-page-viewport'),
              child: dockInContent
                  ? Column(children: [
                      Expanded(child: _viewport()),
                      widget.bottomAccessory!,
                    ])
                  : _viewport(),
            ),
          ]),
          bottomNavigationBar: sideNavigation
              ? (dockInContent ? null : widget.bottomAccessory)
              : Column(mainAxisSize: MainAxisSize.min, children: [
                  if (widget.bottomAccessory != null) widget.bottomAccessory!,
                  MainScreenNavBar(
                    selectedIndex: widget.selectedIndex,
                    onTabSelected: widget.onTabSelected,
                    onQuickActions: widget.onQuickActions,
                    badges: widget.badges,
                  ),
                ]),
        ),
      );
    });
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/app_shell/models/nav_badge_state.dart';
import 'package:zap/features/app_shell/widgets/main_screen_destinations.dart';
import 'package:zap/l10n/app_copy.dart';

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
    final items = mainScreenDestinations(badges);

    // Design: full-width bar on the elevated surface with a top hairline and
    // equal-width slots; Share is the trailing slot, labelled like the tabs so
    // it does not read as a button covering a fourth tab.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTokens.elevatedSurfaceFor(context),
        border: Border(
          top: BorderSide(color: AppTokens.subtleBorderFor(context)),
        ),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: AppTokens.space8),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppTokens.space8, AppTokens.space8, AppTokens.space8, 0),
          child: Row(
            children: [
              for (var index = 0; index < items.length; index++)
                Expanded(
                  child: _NavBarItemButton(
                    icon: items[index].icon,
                    label: items[index].label,
                    count: items[index].count,
                    isSelected: selectedIndex == index,
                    onTap: () => onTabSelected(index),
                  ),
                ),
              Expanded(child: _NavBarShareButton(onTap: onQuickActions)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A nav slot is 56 dp at normal text size and grows with the label, so large
/// text never overflows it: a 32 dp pill, a 4 dp gap, the label and 6 dp slack.
double _navItemHeight(BuildContext context) {
  final label = MediaQuery.textScalerOf(context).scale(12) * 1.2;
  final height = 32 + AppTokens.space4 + label + 6;
  return height < 56 ? 56 : height;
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
    final scheme = Theme.of(context).colorScheme;
    // Brand-blue tint pill on the current tab: a light wash of primary with
    // primary ink in light mode, the dark blue container in dark mode.
    final dark = Theme.of(context).brightness == Brightness.dark;
    final pillColor =
        dark ? scheme.primaryContainer : scheme.primary.withValues(alpha: 0.12);
    final iconColor = isSelected
        ? (dark ? scheme.onPrimaryContainer : scheme.primary)
        : AppTokens.mutedTextFor(context);
    final labelColor = isSelected
        ? AppTokens.textFor(context)
        : AppTokens.mutedTextFor(context);

    return Semantics(
      button: true,
      selected: isSelected,
      // The badge is hidden from screen readers, so the count goes in the label.
      label: count > 0
          ? AppCopy.text('uiNavItemWithCount', [label, '$count'])
          : label,
      onTap: onTap,
      excludeSemantics: true,
      child: _NavSlot(
        onTap: onTap,
        child: SizedBox(
          height: _navItemHeight(context),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: AppMotion.quick,
                curve: AppMotion.ease,
                width: 64,
                height: 32,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTokens.rFull),
                  color: isSelected ? pillColor : Colors.transparent,
                ),
                alignment: Alignment.center,
                child: _NavBarBadge(
                  count: count,
                  child: Icon(icon, color: iconColor, size: 22),
                ),
              ),
              const SizedBox(height: AppTokens.space4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTokens.bodyMd.copyWith(
                  color: labelColor,
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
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

  const _NavBarShareButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: mainScreenShareLabel,
      child: Semantics(
        button: true,
        label: mainScreenShareLabel,
        onTap: onTap,
        excludeSemantics: true,
        child: _NavSlot(
          onTap: onTap,
          child: SizedBox(
            height: _navItemHeight(context),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 32,
                  decoration: BoxDecoration(
                    // The main action: golden Main fill with its AA label.
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(AppTokens.rFull),
                  ),
                  alignment: Alignment.center,
                  child:
                      Icon(LucideIcons.plus, color: scheme.onPrimary, size: 22),
                ),
                const SizedBox(height: AppTokens.space4),
                Text(
                  mainScreenShareLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTokens.bodyMd.copyWith(
                    color: AppTokens.textFor(context),
                    fontSize: 12,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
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
      alignment: AlignmentDirectional.topEnd,
      child: child,
    );
  }
}

/// Keyboard-focusable, hoverable nav slot. Focus draws a ring over the slot
/// (foreground decoration, so layout is unchanged).
class _NavSlot extends StatefulWidget {
  const _NavSlot({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  State<_NavSlot> createState() => _NavSlotState();
}

class _NavSlotState extends State<_NavSlot> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppTokens.r16);
    return Container(
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: _focused
            ? Border.all(color: AppTokens.accentFor(context), width: 2)
            : null,
      ),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: radius,
        onFocusChange: (value) => setState(() => _focused = value),
        child: widget.child,
      ),
    );
  }
}

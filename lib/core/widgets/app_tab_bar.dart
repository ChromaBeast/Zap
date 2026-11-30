import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Count badge shown after a segmented tab label.
class AppTabCount {
  const AppTabCount(this.value, {this.alert = false});

  final int value;

  /// Red "needs attention" badge (e.g. unanswered requests).
  final bool alert;
}

/// Segmented, pill-style TabBar (Figma "Segmented tabs"): a quiet track with
/// a raised white segment for the selected tab and optional count badges.
class AppTabBar extends StatelessWidget {
  final List<String> tabs;
  final List<AppTabCount?>? counts;
  final TabController? controller;
  final ValueChanged<int>? onTap;

  const AppTabBar({
    super.key,
    required this.tabs,
    this.counts,
    this.controller,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tabController = controller ?? DefaultTabController.maybeOf(context);
    return Container(
      padding: const EdgeInsets.all(AppTokens.space4),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.rFull),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: TabBar(
        controller: controller,
        onTap: onTap,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        // Three tabs with count badges need the room the default 16 px takes.
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        splashBorderRadius: BorderRadius.circular(AppTokens.rFull),
        indicator: BoxDecoration(
          color: AppTokens.elevatedSurfaceFor(context),
          borderRadius: BorderRadius.circular(AppTokens.rFull),
          border: Border.all(color: AppTokens.subtleBorderFor(context)),
        ),
        labelColor: AppTokens.textFor(context),
        unselectedLabelColor: AppTokens.mutedTextFor(context),
        labelStyle: AppTokens.label.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
        unselectedLabelStyle: AppTokens.label.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
        ),
        tabs: [
          for (var i = 0; i < tabs.length; i++)
            Tab(
              height: 48,
              child: _TabLabel(
                label: tabs[i],
                count: counts != null && i < counts!.length ? counts![i] : null,
                index: i,
                controller: tabController,
              ),
            ),
        ],
      ),
    );
  }
}

class _TabLabel extends StatelessWidget {
  const _TabLabel({
    required this.label,
    required this.count,
    required this.index,
    required this.controller,
  });

  final String label;
  final AppTabCount? count;
  final int index;
  final TabController? controller;

  @override
  Widget build(BuildContext context) {
    final count = this.count;
    if (count == null || count.value <= 0) return Text(label);
    final animation = controller?.animation;
    Widget badge(bool selected) => _CountBadge(
          count: count,
          selected: selected,
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        const SizedBox(width: 6),
        if (animation == null)
          badge(false)
        else
          AnimatedBuilder(
            animation: animation,
            builder: (context, _) =>
                badge((animation.value - index).abs() < 0.5),
          ),
      ],
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count, required this.selected});

  final AppTabCount count;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final Color fill;
    final Color ink;
    if (count.alert) {
      fill = AppTokens.dangerFor(context);
      ink = AppTokens.isDark(context) ? AppTokens.bgDark : Colors.white;
    } else if (selected) {
      fill = AppTokens.signalBlue.withValues(alpha: 0.14);
      ink = AppTokens.accentFor(context);
    } else {
      fill = AppTokens.elevatedFor(context);
      ink = AppTokens.mutedTextFor(context);
    }
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppTokens.rFull),
      ),
      child: Text(
        '${count.value}',
        style: AppTokens.label.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          height: 1,
          color: ink,
        ),
      ),
    );
  }
}

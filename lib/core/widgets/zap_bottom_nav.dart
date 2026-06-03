import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_badge.dart';

/// Bottom navigation item.
///
/// Props: `icon`, `label`, and optional `badgeCount`.
class ZapBottomNavItem {
  final IconData icon;
  final String label;
  final int badgeCount;

  const ZapBottomNavItem({
    required this.icon,
    required this.label,
    this.badgeCount = 0,
  });
}

/// Four-tab capable Zap bottom navigation.
///
/// Props: `currentIndex`, `onTap`, and optional custom `items`.
///
/// Example:
/// ```dart
/// ZapBottomNav(currentIndex: index, onTap: changeTab)
/// ```
class ZapBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<ZapBottomNavItem>? items;
  final int nearbyBadgeCount;
  final int friendsBadgeCount;
  final int historyBadgeCount;

  const ZapBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.items,
    this.nearbyBadgeCount = 0,
    this.friendsBadgeCount = 0,
    this.historyBadgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedItems = items ??
        [
          const ZapBottomNavItem(icon: LucideIcons.home, label: 'Home'),
          ZapBottomNavItem(
            icon: LucideIcons.radar,
            label: 'Nearby',
            badgeCount: nearbyBadgeCount,
          ),
          ZapBottomNavItem(
            icon: LucideIcons.users,
            label: 'Friends',
            badgeCount: friendsBadgeCount,
          ),
          ZapBottomNavItem(
            icon: LucideIcons.history,
            label: 'History',
            badgeCount: historyBadgeCount,
          ),
        ];

    return Container(
      decoration: BoxDecoration(
        color: ZapTokens.cardFor(context),
        border: Border(
          top: BorderSide(color: ZapTokens.borderFor(context)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: List.generate(resolvedItems.length, (index) {
              final item = resolvedItems[index];
              final selected = index == currentIndex;
              Widget icon = Icon(
                item.icon,
                color: selected
                    ? ZapTokens.signalBlue
                    : ZapTokens.mutedTextFor(context),
              );
              if (item.badgeCount > 0) {
                icon = ZapBadge(count: item.badgeCount, child: icon);
              }
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: ZapMotion.quick,
                        curve: ZapMotion.ease,
                        padding: EdgeInsets.symmetric(
                          horizontal: selected ? ZapTokens.space8 : 0,
                          vertical: ZapTokens.space4,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? ZapTokens.signalBlue.withValues(alpha: 0.12)
                              : Colors.transparent,
                          borderRadius:
                              BorderRadius.circular(ZapTokens.radiusFull),
                        ),
                        child: icon,
                      ),
                      const SizedBox(height: ZapTokens.space4),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ZapTokens.label.copyWith(
                          color: selected
                              ? ZapTokens.signalBlue
                              : ZapTokens.mutedTextFor(context),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

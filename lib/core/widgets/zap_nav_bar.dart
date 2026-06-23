import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'zap_nav_bar_item.dart';

class ZapNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int nearbyBadgeCount;
  final int friendRequestCount;
  final int unseenTransferCount;

  const ZapNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.nearbyBadgeCount = 0,
    this.friendRequestCount = 0,
    this.unseenTransferCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      (icon: LucideIcons.house, label: 'Home', badge: 0),
      (icon: LucideIcons.radar, label: 'Nearby', badge: nearbyBadgeCount),
      (icon: LucideIcons.users, label: 'Friends', badge: friendRequestCount),
      (icon: LucideIcons.history, label: 'History', badge: unseenTransferCount),
    ];

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        ZapTokens.space16,
        0,
        ZapTokens.space16,
        ZapTokens.space16,
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: ZapCard(
            padding: const EdgeInsets.all(ZapTokens.space4),
            elevated: true,
            child: SizedBox(
              height: 58,
              child: Row(
                children: List.generate(items.length, (index) {
                  final item = items[index];
                  final isSelected = index == currentIndex;
                  return Expanded(
                    child: ZapNavBarItem(
                      icon: item.icon,
                      label: item.label,
                      badgeCount: item.badge,
                      isSelected: isSelected,
                      onTap: () => onTap(index),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

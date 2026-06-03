import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_badge.dart';
import 'package:zap/core/widgets/zap_card.dart';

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
      const _NavBarItem(icon: LucideIcons.home, label: 'Home'),
      _NavBarItem(
        icon: LucideIcons.radar,
        label: 'Nearby',
        badgeCount: nearbyBadgeCount,
      ),
      _NavBarItem(
        icon: LucideIcons.users,
        label: 'Friends',
        badgeCount: friendRequestCount,
      ),
      _NavBarItem(
        icon: LucideIcons.history,
        label: 'History',
        badgeCount: unseenTransferCount,
      ),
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
                    child: _ZapNavBarItemWidget(
                      item: item,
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

class _NavBarItem {
  final IconData icon;
  final String label;
  final int badgeCount;

  const _NavBarItem({
    required this.icon,
    required this.label,
    this.badgeCount = 0,
  });
}

class _ZapNavBarItemWidget extends StatefulWidget {
  final _NavBarItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _ZapNavBarItemWidget({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_ZapNavBarItemWidget> createState() => _ZapNavBarItemWidgetState();
}

class _ZapNavBarItemWidgetState extends State<_ZapNavBarItemWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: ZapMotion.quick,
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween<double>(begin: 1.0, end: 1.15), weight: 50),
      TweenSequenceItem(
          tween: Tween<double>(begin: 1.15, end: 1.0), weight: 50),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(covariant _ZapNavBarItemWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = ZapTokens.signalBlue;
    final inactiveColor = ZapTokens.mutedTextFor(context);
    final foregroundColor = widget.isSelected ? activeColor : inactiveColor;

    Widget iconWidget = Icon(
      widget.item.icon,
      color: foregroundColor,
      size: 22,
    );

    if (widget.item.badgeCount > 0) {
      iconWidget = ZapBadge(
        count: widget.item.badgeCount,
        child: iconWidget,
      );
    }

    return Semantics(
      button: true,
      selected: widget.isSelected,
      label: widget.item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: ZapMotion.quick,
          curve: ZapMotion.ease,
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ZapTokens.radiusFull),
            color: widget.isSelected
                ? ZapTokens.signalBlue.withValues(alpha: 0.10)
                : null,
            boxShadow: widget.isSelected
                ? ZapTokens.glow(ZapTokens.signalBlue, 22)
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(scale: _scaleAnimation, child: iconWidget),
              AnimatedSize(
                duration: ZapMotion.quick,
                curve: ZapMotion.ease,
                child: widget.isSelected
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: ZapTokens.space2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              widget.item.label,
                              maxLines: 1,
                              style: ZapTokens.label.copyWith(
                                color: foregroundColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

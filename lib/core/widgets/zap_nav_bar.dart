import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';
import 'package:zap/core/widgets/zap_badge.dart';

class ZapNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int friendRequestCount;
  final int unseenTransferCount;

  const ZapNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.friendRequestCount = 0,
    this.unseenTransferCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkSurface : Colors.white;
    final border = isDark ? AppColors.darkBorder : AppColors.border;

    final items = [
      _NavBarItem(
        icon: LucideIcons.home,
        label: 'Home',
      ),
      _NavBarItem(
        icon: LucideIcons.radio,
        label: 'Radar',
      ),
      _NavBarItem(
        icon: LucideIcons.users,
        label: 'Friends',
        badgeCount: friendRequestCount,
      ),
      _NavBarItem(
        icon: LucideIcons.clock,
        label: 'History',
        badgeCount: unseenTransferCount,
      ),
    ];

    return Container(
      height: 74,
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          top: BorderSide(
            color: border,
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (index) {
            final item = items[index];
            final isSelected = index == currentIndex;

            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(index),
                child: _ZapNavBarItemWidget(
                  item: item,
                  isSelected: isSelected,
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _NavBarItem {
  final IconData icon;
  final String label;
  final int badgeCount;

  _NavBarItem({
    required this.icon,
    required this.label,
    this.badgeCount = 0,
  });
}

class _ZapNavBarItemWidget extends StatefulWidget {
  final _NavBarItem item;
  final bool isSelected;

  const _ZapNavBarItemWidget({
    required this.item,
    required this.isSelected,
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
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 1.15), weight: 50),
      TweenSequenceItem(tween: Tween<double>(begin: 1.15, end: 1.0), weight: 50),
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
    final activeColor = AppColors.primary;
    final inactiveColor = AppColors.getTextSecondary(context);

    Widget iconWidget = Icon(
      widget.item.icon,
      color: widget.isSelected ? activeColor : inactiveColor,
      size: 24,
    );

    if (widget.item.badgeCount > 0) {
      iconWidget = ZapBadge(
        count: widget.item.badgeCount,
        child: iconWidget,
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ScaleTransition(
          scale: _scaleAnimation,
          child: iconWidget,
        ),
        const SizedBox(height: 4),
        Text(
          widget.item.label,
          style: AppTextStyles.labelSmall.copyWith(
            color: widget.isSelected ? activeColor : inactiveColor,
            fontWeight: widget.isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 4),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: widget.isSelected ? 16 : 0,
          height: 2,
          decoration: BoxDecoration(
            color: activeColor,
            borderRadius: BorderRadius.circular(AppRadius.radiusFull),
          ),
        ),
      ],
    );
  }
}

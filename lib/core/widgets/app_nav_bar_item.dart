import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_badge.dart';

class AppNavBarItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final int badgeCount;
  final bool isSelected;
  final VoidCallback onTap;

  const AppNavBarItem({
    super.key,
    required this.icon,
    required this.label,
    this.badgeCount = 0,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<AppNavBarItem> createState() => _ZapNavBarItemState();
}

class _ZapNavBarItemState extends State<AppNavBarItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.quick,
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween<double>(begin: 1.0, end: 1.15), weight: 50),
      TweenSequenceItem(
          tween: Tween<double>(begin: 1.15, end: 1.0), weight: 50),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(covariant AppNavBarItem oldWidget) {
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
    final activeColor = Theme.of(context).colorScheme.primary;
    final inactiveColor = AppTokens.mutedTextFor(context);
    final foregroundColor = widget.isSelected ? activeColor : inactiveColor;

    Widget iconWidget = Icon(
      widget.icon,
      color: foregroundColor,
      size: 22,
    );

    if (widget.badgeCount > 0) {
      iconWidget = AppBadge(
        count: widget.badgeCount,
        child: iconWidget,
      );
    }

    return Semantics(
      button: true,
      selected: widget.isSelected,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: AppMotion.quick,
          curve: AppMotion.ease,
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTokens.radiusFull),
            color: widget.isSelected
                ? activeColor.withValues(alpha: 0.10)
                : null,
            boxShadow: widget.isSelected
                ? AppTokens.glow(activeColor, 22)
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(scale: _scaleAnimation, child: iconWidget),
              AnimatedSize(
                duration: AppMotion.quick,
                curve: AppMotion.ease,
                child: widget.isSelected
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: AppTokens.space2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              widget.label,
                              maxLines: 1,
                              style: AppTokens.label.copyWith(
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

import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_badge.dart';

class ZapNavBarItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final int badgeCount;
  final bool isSelected;
  final VoidCallback onTap;

  const ZapNavBarItem({
    super.key,
    required this.icon,
    required this.label,
    this.badgeCount = 0,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<ZapNavBarItem> createState() => _ZapNavBarItemState();
}

class _ZapNavBarItemState extends State<ZapNavBarItem>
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
  void didUpdateWidget(covariant ZapNavBarItem oldWidget) {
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
      widget.icon,
      color: foregroundColor,
      size: 22,
    );

    if (widget.badgeCount > 0) {
      iconWidget = ZapBadge(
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
                              widget.label,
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

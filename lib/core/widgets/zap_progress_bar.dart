import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ZapProgressBar extends StatefulWidget {
  final double value;
  final Color? color;
  final Color? backgroundColor;
  final double height;
  final String? label;
  final bool animate;

  const ZapProgressBar({
    super.key,
    required this.value,
    this.color,
    this.backgroundColor,
    this.height = 8,
    this.label,
    this.animate = true,
  });

  @override
  State<ZapProgressBar> createState() => _ZapProgressBarState();
}

class _ZapProgressBarState extends State<ZapProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: ZapMotion.glacial,
    );
    _sync();
  }

  @override
  void didUpdateWidget(covariant ZapProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final shouldAnimate = widget.animate && widget.value < 1;
    if (shouldAnimate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!shouldAnimate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = widget.color ?? Theme.of(context).colorScheme.primary;
    final inactiveColor =
        widget.backgroundColor ?? ZapTokens.elevatedFor(context);
    final clamped = widget.value.clamp(0.0, 1.0);

    return Semantics(
      label: widget.label ?? 'Progress',
      value: '${(clamped * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.height / 2),
        child: Container(
          height: widget.height,
          width: double.infinity,
          color: inactiveColor,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final targetWidth = constraints.maxWidth * clamped;
              return Align(
                alignment: Alignment.centerLeft,
                child: AnimatedContainer(
                  duration: ZapMotion.quick,
                  curve: ZapMotion.ease,
                  width: targetWidth,
                  height: widget.height,
                  decoration: BoxDecoration(
                    color: activeColor,
                    borderRadius: BorderRadius.circular(widget.height / 2),
                    boxShadow: ZapTokens.glow(activeColor, 10),
                  ),
                  child: widget.animate && clamped < 1
                      ? AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) => DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment(-1 + _controller.value * 2, 0),
                                end: Alignment(0 + _controller.value * 2, 0),
                                colors: [
                                  Colors.white.withValues(alpha: 0),
                                  Colors.white.withValues(alpha: 0.46),
                                  Colors.white.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        )
                      : null,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

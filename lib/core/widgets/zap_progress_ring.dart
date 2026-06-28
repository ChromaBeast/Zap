import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ZapProgressRing extends StatelessWidget {
  final double value;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? backgroundColor;
  final Widget? child;

  const ZapProgressRing({
    super.key,
    required this.value,
    this.size = 48,
    this.strokeWidth = 4,
    this.color,
    this.backgroundColor,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? Theme.of(context).colorScheme.primary;
    final inactiveColor = backgroundColor ?? ZapTokens.elevatedFor(context);
    final clamped = value.clamp(0.0, 1.0);

    return Semantics(
      label: 'Progress',
      value: '${(clamped * 100).round()}%',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: ZapTokens.glow(activeColor, size * 0.24),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: clamped),
              duration: ZapMotion.quick,
              curve: ZapMotion.ease,
              builder: (context, val, child) {
                return CircularProgressIndicator(
                  value: val,
                  strokeWidth: strokeWidth,
                  strokeCap: StrokeCap.round,
                  valueColor: AlwaysStoppedAnimation<Color>(activeColor),
                  backgroundColor: inactiveColor,
                );
              },
            ),
            if (child != null) child!,
          ],
        ),
      ),
    );
  }
}

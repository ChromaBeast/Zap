import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';

class AppProgressRing extends StatelessWidget {
  final double value;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? backgroundColor;
  final Widget? child;

  const AppProgressRing({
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
    final inactiveColor = backgroundColor ?? AppTokens.elevatedFor(context);
    final clamped = value.clamp(0.0, 1.0);

    return Semantics(
      label: AppCopy.text('ui1a36a166'),
      value: '${(clamped * 100).round()}%',
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: AppTokens.glow(activeColor, size * 0.24),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: clamped),
              duration: AppMotion.quick,
              curve: AppMotion.ease,
              // A loose Stack let the indicator fall back to its 36px default
              // instead of [size], leaving the child too little room.
              builder: (context, val, child) {
                return SizedBox.square(
                  dimension: size,
                  child: CircularProgressIndicator(
                    value: val,
                    strokeWidth: strokeWidth,
                    strokeCap: StrokeCap.round,
                    valueColor: AlwaysStoppedAnimation<Color>(activeColor),
                    backgroundColor: inactiveColor,
                  ),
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

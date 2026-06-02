import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_colors.dart';

class ZapProgressRing extends StatelessWidget {
  final double value; // 0.0 to 1.0
  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? backgroundColor;

  const ZapProgressRing({
    super.key,
    required this.value,
    this.size = 48,
    this.strokeWidth = 4,
    this.color,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.primary;
    final inactiveColor = backgroundColor ?? (Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkBorder
        : AppColors.primaryLight);

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: value.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
        builder: (context, val, child) {
          return CircularProgressIndicator(
            value: val,
            strokeWidth: strokeWidth,
            valueColor: AlwaysStoppedAnimation<Color>(activeColor),
            backgroundColor: inactiveColor,
          );
        },
      ),
    );
  }
}

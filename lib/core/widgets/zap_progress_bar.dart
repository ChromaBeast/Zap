import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_colors.dart';

class ZapProgressBar extends StatelessWidget {
  final double value; // 0.0 to 1.0
  final Color? color;
  final Color? backgroundColor;
  final double height;

  const ZapProgressBar({
    super.key,
    required this.value,
    this.color,
    this.backgroundColor,
    this.height = 8,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.primary;
    final inactiveColor = backgroundColor ?? (Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkBorder
        : AppColors.primaryLight);

    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: Container(
        height: height,
        width: double.infinity,
        color: inactiveColor,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double targetWidth = constraints.maxWidth * value.clamp(0.0, 1.0);
            return Align(
              alignment: Alignment.centerLeft,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
                width: targetWidth,
                height: height,
                decoration: BoxDecoration(
                  color: activeColor,
                  borderRadius: BorderRadius.circular(height / 2),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

class AppScreenBackground extends StatelessWidget {
  final Widget child;

  const AppScreenBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        gradient: isDark
            ? const RadialGradient(
                center: Alignment(-0.8, -0.6),
                radius: 1.4,
                colors: [
                  Color(0xFF1E1B4B), // Deep indigo ambient glow
                  Color(0xFF0F172A), // Midnight background
                  Color(0xFF090D16), // Rich dark slate
                ],
                stops: [0.0, 0.5, 1.0],
              )
            : const RadialGradient(
                center: Alignment(-0.8, -0.6),
                radius: 1.4,
                colors: [
                  Color(0xFFEFF6FF), // Soft sky blue ambient
                  Color(0xFFFAF9F7), // Warm light background
                  Color(0xFFF1F5F9), // Subtle light surface
                ],
                stops: [0.0, 0.5, 1.0],
              ),
      ),
      child: child,
    );
  }
}

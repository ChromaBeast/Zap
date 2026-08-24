import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Lightweight ambient aura background for auth screens.
///
/// Draws a subtle, soft top-glow and faint grid texture inspired by the
/// modern app aesthetic without incurring GPU-heavy backdrop filters or
/// continuous repainting timers.
class AuthAuraBackground extends StatelessWidget {
  const AuthAuraBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    return IgnorePointer(
      child: CustomPaint(
        painter: _AuraPainter(isDark: isDark),
        size: Size.infinite,
      ),
    );
  }
}

class _AuraPainter extends CustomPainter {
  final bool isDark;

  const _AuraPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.22);
    final auraRadius = size.width * 0.75;

    // Primary blue/purple ambient orb
    final blueAlpha = isDark ? 0.09 : 0.07;
    final purpleAlpha = isDark ? 0.07 : 0.05;

    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppTokens.signalBlue.withValues(alpha: blueAlpha),
          AppTokens.signalPurple.withValues(alpha: purpleAlpha),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: auraRadius));

    canvas.drawCircle(center, auraRadius, auraPaint);

    // Subtle secondary accent orb for depth
    final secondaryCenter = Offset(size.width * 0.7, size.height * 0.12);
    final secondaryRadius = size.width * 0.5;
    final secondaryPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppTokens.signalPurple.withValues(alpha: purpleAlpha * 0.8),
          Colors.transparent,
        ],
        stops: const [0.0, 1.0],
      ).createShader(Rect.fromCircle(
        center: secondaryCenter,
        radius: secondaryRadius,
      ));

    canvas.drawCircle(secondaryCenter, secondaryRadius, secondaryPaint);

    // Subtle grid overlay
    final gridPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.02)
          : Colors.black.withValues(alpha: 0.025)
      ..strokeWidth = 0.75;

    const spacing = 32.0;
    final maxGridHeight = size.height * 0.55;

    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, maxGridHeight), gridPaint);
    }
    for (double y = 0; y < maxGridHeight; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AuraPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

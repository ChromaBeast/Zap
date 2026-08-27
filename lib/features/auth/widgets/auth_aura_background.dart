import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Renders the signature 4-point aurora star & subtle grid using Zap brand colors.
class AuthAuraBackground extends StatelessWidget {
  final bool centeredStar;

  const AuthAuraBackground({
    super.key,
    this.centeredStar = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    return IgnorePointer(
      child: CustomPaint(
        painter: _AuroraStarPainter(
          isDark: isDark,
          centered: centeredStar,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _AuroraStarPainter extends CustomPainter {
  final bool isDark;
  final bool centered;

  const _AuroraStarPainter({required this.isDark, required this.centered});

  @override
  void paint(Canvas canvas, Size size) {
    final starCenter = centered
        ? Offset(size.width * 0.5, size.height * 0.28)
        : Offset(size.width * 0.72, size.height * 0.16);
    final starSize = centered ? size.width * 0.7 : size.width * 0.55;

    // 1. Subtle grid background with Zap Signal Blue
    final gridPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.02)
          : AppTokens.signalBlue.withValues(alpha: 0.035)
      ..strokeWidth = 0.75;

    const spacing = 36.0;
    final gridBottom = size.height * 0.65;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, gridBottom), gridPaint);
    }
    for (double y = 0; y < gridBottom; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // 2. Multi-point Aurora Glow using Zap Brand Palette
    final alphaMultiplier = isDark ? 0.35 : 0.28;

    // Horizontal Teal/Cyan lobe
    final tealRect = Rect.fromCenter(
      center: starCenter.translate(-starSize * 0.25, 0),
      width: starSize * 0.9,
      height: starSize * 0.38,
    );
    final tealPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppTokens.tealSignal.withValues(alpha: 0.45 * alphaMultiplier),
          Colors.transparent,
        ],
      ).createShader(tealRect);
    canvas.drawOval(tealRect, tealPaint);

    // Vertical Signal Purple lobe
    final purpleRect = Rect.fromCenter(
      center: starCenter.translate(0, -starSize * 0.22),
      width: starSize * 0.38,
      height: starSize * 0.9,
    );
    final purplePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppTokens.signalPurple.withValues(alpha: 0.50 * alphaMultiplier),
          Colors.transparent,
        ],
      ).createShader(purpleRect);
    canvas.drawOval(purpleRect, purplePaint);

    // Central 4-point star gradient diamond with Signal Blue
    final starPath = Path();
    final r = starSize * 0.55;
    final innerR = r * 0.22;
    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 2;
      final nextAngle = angle + math.pi / 4;
      if (i == 0) {
        starPath.moveTo(
          starCenter.dx + r * math.cos(angle),
          starCenter.dy + r * math.sin(angle),
        );
      } else {
        starPath.lineTo(
          starCenter.dx + r * math.cos(angle),
          starCenter.dy + r * math.sin(angle),
        );
      }
      starPath.lineTo(
        starCenter.dx + innerR * math.cos(nextAngle),
        starCenter.dy + innerR * math.sin(nextAngle),
      );
    }
    starPath.close();

    final starPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppTokens.signalBlue.withValues(alpha: 0.7 * alphaMultiplier),
          AppTokens.signalPurple.withValues(alpha: 0.35 * alphaMultiplier),
          Colors.transparent,
        ],
        stops: const [0.0, 0.60, 1.0],
      ).createShader(Rect.fromCircle(center: starCenter, radius: r));

    canvas.drawPath(starPath, starPaint);

    // 3. Central bright core with Signal Blue
    final coreRect = Rect.fromCircle(center: starCenter, radius: starSize * 0.18);
    final corePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppTokens.signalBlue.withValues(alpha: 0.60 * alphaMultiplier),
          Colors.transparent,
        ],
      ).createShader(coreRect);
    canvas.drawOval(coreRect, corePaint);
  }

  @override
  bool shouldRepaint(covariant _AuroraStarPainter old) =>
      old.isDark != isDark || old.centered != centered;
}

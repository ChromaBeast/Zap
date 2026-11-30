import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Renders ambient animated glow backgrounds for AppScaffold.
class AppAmbientPainter extends CustomPainter {
  const AppAmbientPainter({
    required this.mode,
    required this.progress,
    required this.isDark,
    required this.baseColor,
  });

  final AmbientMode mode;
  final double progress;
  final bool isDark;
  final Color baseColor;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = switch (mode) {
      AmbientMode.pulse => 1 + (0.18 * progress),
      AmbientMode.particles => 1 + (0.04 * math.sin(progress * math.pi * 2)),
      AmbientMode.breathe => 1 + (0.08 * math.sin(progress * math.pi * 2)),
      AmbientMode.none => 1.0,
    };
    final opacityBase = isDark ? 0.16 : 0.10;
    final opacity = switch (mode) {
      AmbientMode.pulse => opacityBase + (0.04 * progress),
      AmbientMode.particles => opacityBase * 0.9,
      AmbientMode.breathe => opacityBase,
      AmbientMode.none => 0.0,
    };

    _paintWash(
      canvas,
      size,
      center: Offset(size.width * 0.28, size.height * 0.18),
      radius: size.longestSide * 0.72 * scale,
      color: baseColor.withValues(alpha: opacity),
    );

    if (mode != AmbientMode.pulse) {
      _paintWash(
        canvas,
        size,
        center: Offset(
          size.width * (0.82 + 0.05 * math.sin(progress * math.pi * 2)),
          size.height * 0.72,
        ),
        radius: size.longestSide * 0.56,
        color: AppTokens.signalAmber.withValues(alpha: opacity * 0.72),
      );
    }

    if (mode == AmbientMode.particles) {
      _paintParticles(canvas, size, opacity);
    }
  }

  void _paintWash(
    Canvas canvas,
    Size size, {
    required Offset center,
    required double radius,
    required Color color,
  }) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color,
          color.withValues(alpha: color.a * 0.32),
          color.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawRect(Offset.zero & size, paint);
  }

  void _paintParticles(Canvas canvas, Size size, double opacity) {
    final paint = Paint()
      ..color = baseColor.withValues(alpha: opacity * 0.72)
      ..style = PaintingStyle.fill;
    for (var i = 0; i < 18; i++) {
      final t = (progress + i / 18) % 1;
      final x = size.width * ((i * 37 % 100) / 100);
      final y = size.height * t;
      canvas.drawCircle(Offset(x, y), 1.2 + (i % 3), paint);
    }
  }

  @override
  bool shouldRepaint(covariant AppAmbientPainter oldDelegate) =>
      oldDelegate.mode != mode ||
      oldDelegate.progress != progress ||
      oldDelegate.isDark != isDark ||
      oldDelegate.baseColor != baseColor;
}

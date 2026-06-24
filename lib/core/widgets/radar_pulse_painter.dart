import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:zap/core/widgets/zap_radar_pulse.dart';

class RadarPulsePainter extends CustomPainter {
  final Animation<double> animation;
  final bool active;
  final Color color;
  final int ringCount;
  final bool showGrid;
  final bool showSweep;
  final bool showParticles;
  final List<ZapRadarMarker> markers;

  const RadarPulsePainter({
    required this.animation,
    required this.active,
    required this.color,
    required this.ringCount,
    required this.showGrid,
    required this.showSweep,
    required this.showParticles,
    required this.markers,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.shortestSide / 2;

    if (showGrid) _paintGrid(canvas, center, maxRadius);
    if (showSweep && active) _paintSweep(canvas, center, maxRadius);
    _paintPulseRings(canvas, center, maxRadius);
    _paintMarkerGlows(canvas, center, maxRadius);
    if (showParticles && active) _paintParticles(canvas, center, maxRadius);
  }

  void _paintGrid(Canvas canvas, Offset center, double maxRadius) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: 0.12);

    for (var i = 1; i <= 3; i++) {
      canvas.drawCircle(center, maxRadius * i / 3, paint);
    }
    canvas.drawLine(
      Offset(center.dx - maxRadius, center.dy),
      Offset(center.dx + maxRadius, center.dy),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - maxRadius),
      Offset(center.dx, center.dy + maxRadius),
      paint,
    );
  }

  void _paintSweep(Canvas canvas, Offset center, double maxRadius) {
    final angle = animation.value * math.pi * 2;
    final path = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(
        Rect.fromCircle(center: center, radius: maxRadius),
        angle - 0.42,
        0.42,
        false,
      )
      ..close();
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: 0.28),
          color.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius));
    canvas.drawPath(path, paint);
  }

  void _paintPulseRings(Canvas canvas, Offset center, double maxRadius) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (var i = 0; i < ringCount; i++) {
      final phase =
          active ? (animation.value + i / ringCount) % 1 : (i + 1) / ringCount;
      paint.color = color.withValues(alpha: active ? (1 - phase) * 0.34 : 0.2);
      canvas.drawCircle(center, maxRadius * phase, paint);
    }
  }

  void _paintMarkerGlows(Canvas canvas, Offset center, double maxRadius) {
    for (final marker in markers) {
      final position = Offset(
        center.dx + marker.position.dx.clamp(-1.0, 1.0) * maxRadius * 0.72,
        center.dy + marker.position.dy.clamp(-1.0, 1.0) * maxRadius * 0.72,
      );
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = marker.color.withValues(alpha: active ? 0.16 : 0.09);
      canvas.drawCircle(position, maxRadius * 0.11, paint);
    }
  }

  void _paintParticles(Canvas canvas, Offset center, double maxRadius) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 7; i++) {
      final phase = (animation.value + i / 7) % 1;
      final angle = (i * 1.9) + animation.value * math.pi * 2;
      final radius = maxRadius * (0.18 + phase * 0.7);
      paint.color = color.withValues(alpha: (1 - phase) * 0.3);
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * radius,
        (maxRadius * 0.025).clamp(1.5, 4.0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant RadarPulsePainter oldDelegate) =>
      oldDelegate.animation != animation ||
      oldDelegate.active != active ||
      oldDelegate.color != color ||
      oldDelegate.ringCount != ringCount ||
      oldDelegate.showGrid != showGrid ||
      oldDelegate.showSweep != showSweep ||
      oldDelegate.showParticles != showParticles ||
      oldDelegate.markers != markers;
}

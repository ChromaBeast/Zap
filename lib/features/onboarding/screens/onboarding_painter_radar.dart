import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'onboarding_painter.dart';

void paintRadarIllustration({
  required Canvas canvas,
  required Size size,
  required double progress,
  required OnboardingPageData data,
  required Color textColor,
  required Color mutedTextColor,
}) {
  final center = Offset(size.width / 2, size.height * 0.36);
  final radius = size.shortestSide * 0.34;
  
  // Smooth grid lines
  final ringPaint = Paint()
    ..color = mutedTextColor.withValues(alpha: 0.12)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2;
    
  for (var i = 1; i <= 4; i++) {
    canvas.drawCircle(center, radius * i / 4, ringPaint);
  }
  
  for (var i = 0; i < 8; i++) {
    final angle = i * math.pi / 4;
    canvas.drawLine(
      center,
      center + Offset(math.cos(angle), math.sin(angle)) * radius,
      ringPaint,
    );
  }

  // Sweep light glow
  final sweepAngle = progress * math.pi * 2;
  final sweepPath = Path()
    ..moveTo(center.dx, center.dy)
    ..arcTo(
      Rect.fromCircle(center: center, radius: radius),
      sweepAngle,
      math.pi / 4,
      false,
    )
    ..close();
    
  final sweepPaint = Paint()
    ..shader = RadialGradient(
      colors: [
        data.color.withValues(alpha: 0.24),
        data.color.withValues(alpha: 0.05),
        data.color.withValues(alpha: 0.0),
      ],
    ).createShader(Rect.fromCircle(center: center, radius: radius));
    
  canvas.drawPath(sweepPath, sweepPaint);

  // Glowing scan line
  final scanLinePaint = Paint()
    ..color = data.color.withValues(alpha: 0.7)
    ..strokeWidth = 2.0
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(
    center,
    center + Offset(math.cos(sweepAngle), math.sin(sweepAngle)) * radius,
    scanLinePaint,
  );

  // Radar markers (devices detected)
  final markerPaint = Paint()
    ..color = data.color
    ..style = PaintingStyle.fill;
    
  final outerGlowPaint = Paint()
    ..style = PaintingStyle.fill;

  for (final marker in const [
    Offset(-0.44, -0.18),
    Offset(0.22, -0.36),
    Offset(0.48, 0.18),
    Offset(-0.18, 0.42),
  ]) {
    final pulse = (progress + marker.dx.abs()) % 1;
    final point = center + Offset(marker.dx * radius, marker.dy * radius);
    
    // Pulse animation
    canvas.drawCircle(
      point,
      14 + pulse * 16,
      outerGlowPaint..color = data.color.withValues(alpha: (1 - pulse) * 0.22),
    );
    
    // Marker circle
    canvas.drawCircle(point, 6, markerPaint);
    
    // Highlight dot
    canvas.drawCircle(
      point,
      2,
      Paint()..color = Colors.white,
    );
  }
}

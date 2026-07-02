import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'onboarding_painter.dart';

void paintFileStackIllustration({
  required Canvas canvas,
  required Size size,
  required double progress,
  required OnboardingPageData data,
  required Color mutedTextColor,
  required bool isDark,
}) {
  final center = Offset(size.width / 2, size.height * 0.38);
  
  final trayPaint = Paint()
    ..color = mutedTextColor.withValues(alpha: 0.08)
    ..style = PaintingStyle.fill;
  final trayBorder = Paint()
    ..color = mutedTextColor.withValues(alpha: 0.12)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;
    
  final trayRect = RRect.fromRectAndRadius(
    Rect.fromCenter(center: center.translate(0, 84), width: 220, height: 48),
    const Radius.circular(20),
  );
  canvas.drawRRect(trayRect, trayPaint);
  canvas.drawRRect(trayRect, trayBorder);

  for (var i = 0; i < 4; i++) {
    final lift = math.sin((progress + i * 0.2) * math.pi * 2) * 6;
    final offset = Offset((i - 1.5) * 16.0, i * -12.0 + lift);
    final itemCenter = center + offset;
    
    final rect = Rect.fromCenter(
      center: itemCenter,
      width: 76,
      height: 98,
    );
    
    canvas.save();
    canvas.translate(rect.center.dx, rect.center.dy);
    canvas.rotate((i - 1.5) * 0.04);
    
    final cardRRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: rect.width, height: rect.height),
      const Radius.circular(12),
    );
    
    canvas.drawRRect(
      cardRRect,
      Paint()
        ..color = Colors.black.withValues(alpha: isDark ? 0.25 : 0.08)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    
    canvas.drawRRect(
      cardRRect,
      Paint()..color = isDark ? AppTokens.surfaceDark : AppTokens.surface,
    );
    
    canvas.drawRRect(
      cardRRect,
      Paint()
        ..color = (i == 3 ? data.color : mutedTextColor).withValues(alpha: i == 3 ? 0.5 : 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    
    final barPaint = Paint()
      ..color = (i == 3 ? data.color : mutedTextColor.withValues(alpha: 0.3))
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-28, -38, 56, 12),
        const Radius.circular(4),
      ),
      barPaint,
    );
    
    final linePaint = Paint()
      ..color = mutedTextColor.withValues(alpha: 0.15)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-22, -10), const Offset(22, -10), linePaint);
    canvas.drawLine(const Offset(-22, 2), const Offset(10, 2), linePaint);
    canvas.drawLine(const Offset(-22, 14), const Offset(18, 14), linePaint);

    canvas.restore();
  }
}

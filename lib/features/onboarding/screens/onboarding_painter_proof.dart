import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'onboarding_painter.dart';

void paintProofIllustration({
  required Canvas canvas,
  required Size size,
  required double progress,
  required OnboardingPageData data,
  required Color mutedTextColor,
  required bool isDark,
}) {
  final center = Offset(size.width / 2, size.height * 0.38);
  
  final receiptRect = Rect.fromCenter(center: center, width: 210, height: 230);
  final receipt = RRect.fromRectAndRadius(receiptRect, const Radius.circular(20));
  
  canvas.drawRRect(
    receipt,
    Paint()
      ..color = Colors.black.withValues(alpha: isDark ? 0.25 : 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
  );
  
  canvas.drawRRect(
    receipt,
    Paint()..color = (isDark ? AppTokens.surfaceDark : AppTokens.surface).withValues(alpha: 0.9),
  );
  
  canvas.drawRRect(
    receipt,
    Paint()
      ..color = mutedTextColor.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5,
  );

  final linePaint = Paint()
    ..color = mutedTextColor.withValues(alpha: 0.12)
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 6;
    
  for (var i = 0; i < 4; i++) {
    final y = center.dy - 35 + i * 28;
    canvas.drawLine(
      Offset(center.dx - 60, y),
      Offset(center.dx + 60 - i * 12, y),
      linePaint,
    );
  }

  final checkCenter = center.translate(0, -96);
  final badgeRadius = 40.0;
  
  canvas.drawCircle(
    checkCenter,
    badgeRadius + 8,
    Paint()
      ..color = data.color.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
  );
  
  canvas.drawCircle(
    checkCenter,
    badgeRadius,
    Paint()..color = isDark ? AppTokens.raisedDark : AppTokens.raised,
  );
  
  canvas.drawCircle(
    checkCenter,
    badgeRadius,
    Paint()
      ..color = data.color.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0,
  );

  final orbitPaint = Paint()..style = PaintingStyle.fill;
  for (var i = 0; i < 6; i++) {
    final angle = progress * math.pi * 2 + i * math.pi * 2 / 6;
    final dotPos = checkCenter + Offset(math.cos(angle), math.sin(angle)) * (badgeRadius + 18);
    
    canvas.drawCircle(
      dotPos,
      3.5,
      orbitPaint..color = (i % 2 == 0 ? data.color : data.accent).withValues(alpha: 0.8),
    );
  }

  final checkPathPaint = Paint()
    ..color = data.color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 6.0;
    
  final checkPath = Path()
    ..moveTo(checkCenter.dx - 14, checkCenter.dy - 2)
    ..lineTo(checkCenter.dx - 3, checkCenter.dy + 9)
    ..lineTo(checkCenter.dx + 16, checkCenter.dy - 11);
    
  canvas.drawPath(checkPath, checkPathPaint);
}

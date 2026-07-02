import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'onboarding_painter.dart';

void paintTransferIllustration({
  required Canvas canvas,
  required Size size,
  required double progress,
  required OnboardingPageData data,
  required Color mutedTextColor,
  required bool isDark,
}) {
  final devWidth = 72.0;
  final devHeight = 118.0;
  
  final deviceFillPaint = Paint()
    ..color = (isDark ? AppTokens.surfaceDark : AppTokens.surface)
        .withValues(alpha: 0.6)
    ..style = PaintingStyle.fill;
    
  final deviceBorderPaint = Paint()
    ..color = mutedTextColor.withValues(alpha: 0.15)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;
    
  final leftRect = Rect.fromLTWH(size.width * 0.14, size.height * 0.28, devWidth, devHeight);
  final rightRect = Rect.fromLTWH(size.width * 0.68, size.height * 0.34, devWidth, devHeight);
  
  final left = RRect.fromRectAndRadius(leftRect, const Radius.circular(16));
  final right = RRect.fromRectAndRadius(rightRect, const Radius.circular(16));
  
  final dotPaint = Paint()..color = mutedTextColor.withValues(alpha: 0.25);
  
  canvas.drawRRect(left, deviceFillPaint);
  canvas.drawRRect(left, deviceBorderPaint);
  canvas.drawCircle(Offset(leftRect.center.dx, leftRect.top + 8), 2.5, dotPaint);
  
  canvas.drawRRect(right, deviceFillPaint);
  canvas.drawRRect(right, deviceBorderPaint);
  canvas.drawCircle(Offset(rightRect.center.dx, rightRect.top + 8), 2.5, dotPaint);

  final arcPaint = Paint()
    ..strokeWidth = 2.5
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
    
  for (var i = 0; i < 4; i++) {
    final phase = (progress + i / 4) % 1;
    final path = Path()
      ..moveTo(leftRect.right, leftRect.top + 35 + i * 15)
      ..quadraticBezierTo(
        size.width * 0.44,
        size.height * 0.16 + (i * 20),
        rightRect.left,
        rightRect.top + 25 + i * 15,
      );
    canvas.drawPath(
      path,
      arcPaint..color = data.color.withValues(alpha: 0.08 + phase * 0.5),
    );
  }

  final filePhase = Curves.easeInOut.transform(progress);
  final fileCenter = Offset.lerp(
    Offset(leftRect.center.dx, leftRect.center.dy),
    Offset(rightRect.center.dx, rightRect.center.dy),
    filePhase,
  )!;
  
  final fileCardRect = Rect.fromCenter(center: fileCenter, width: 36, height: 46);
  final fileCard = RRect.fromRectAndRadius(fileCardRect, const Radius.circular(8));
  
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: fileCenter, width: 44, height: 54),
      const Radius.circular(10),
    ),
    Paint()
      ..color = data.color.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
  );
  
  canvas.drawRRect(
    fileCard,
    Paint()..color = (isDark ? AppTokens.raisedDark : AppTokens.raised),
  );
  canvas.drawRRect(
    fileCard,
    Paint()
      ..color = data.color.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5,
  );
  
  final docLinePaint = Paint()
    ..color = data.color.withValues(alpha: 0.6)
    ..strokeWidth = 2.5
    ..strokeCap = StrokeCap.round;
    
  canvas.drawLine(
    Offset(fileCenter.dx - 10, fileCenter.dy - 10),
    Offset(fileCenter.dx + 10, fileCenter.dy - 10),
    docLinePaint,
  );
  canvas.drawLine(
    Offset(fileCenter.dx - 10, fileCenter.dy - 2),
    Offset(fileCenter.dx + 5, fileCenter.dy - 2),
    docLinePaint,
  );
  canvas.drawLine(
    Offset(fileCenter.dx - 10, fileCenter.dy + 6),
    Offset(fileCenter.dx + 8, fileCenter.dy + 6),
    docLinePaint,
  );
}

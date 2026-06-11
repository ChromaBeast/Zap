import 'dart:math' as math;
import 'package:flutter/material.dart';

enum OnboardingIllustrationKind { radar, fileStack, transfer, proof }

class OnboardingPageData {
  final String title;
  final String description;
  final Color color;
  final Color accent;
  final OnboardingIllustrationKind painter;

  const OnboardingPageData({
    required this.title,
    required this.description,
    required this.color,
    required this.accent,
    required this.painter,
  });
}

class OnboardingPainter extends CustomPainter {
  final double progress;
  final OnboardingPageData data;

  const OnboardingPainter({
    required this.progress,
    required this.data,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [data.color, data.accent],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    switch (data.painter) {
      case OnboardingIllustrationKind.radar:
        _paintRadar(canvas, size);
        break;
      case OnboardingIllustrationKind.fileStack:
        _paintFileStack(canvas, size);
        break;
      case OnboardingIllustrationKind.transfer:
        _paintTransfer(canvas, size);
        break;
      case OnboardingIllustrationKind.proof:
        _paintProof(canvas, size);
        break;
    }
  }

  void _paintRadar(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.32);
    final radius = size.shortestSide * 0.34;
    final ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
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

    final sweepAngle = progress * math.pi * 2;
    final sweepPath = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(
        Rect.fromCircle(center: center, radius: radius),
        sweepAngle,
        math.pi / 5,
        false,
      )
      ..close();
    canvas.drawPath(
      sweepPath,
      Paint()..color = Colors.white.withValues(alpha: 0.24),
    );

    final markerPaint = Paint()..color = Colors.white.withValues(alpha: 0.82);
    for (final marker in const [
      Offset(-0.44, -0.18),
      Offset(0.22, -0.36),
      Offset(0.48, 0.18),
      Offset(-0.18, 0.42),
    ]) {
      final pulse = (progress + marker.dx.abs()) % 1;
      final point = center + Offset(marker.dx * radius, marker.dy * radius);
      canvas.drawCircle(
        point,
        18 + pulse * 12,
        Paint()..color = Colors.white.withValues(alpha: (1 - pulse) * 0.18),
      );
      canvas.drawCircle(point, 9, markerPaint);
    }
  }

  void _paintTransfer(Canvas canvas, Size size) {
    final devicePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..style = PaintingStyle.fill;
    final left = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.12, size.height * 0.22, 78, 126),
      const Radius.circular(22),
    );
    final right = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.68, size.height * 0.30, 78, 126),
      const Radius.circular(22),
    );
    canvas.drawRRect(left, devicePaint);
    canvas.drawRRect(right, devicePaint);

    final arcPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.74)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 5; i++) {
      final phase = (progress + i / 5) % 1;
      final path = Path()
        ..moveTo(size.width * 0.26, size.height * (0.30 + i * 0.035))
        ..quadraticBezierTo(
          size.width * (0.43 + math.sin(phase * math.pi * 2) * 0.06),
          size.height * (0.14 + phase * 0.28),
          size.width * 0.72,
          size.height * (0.36 + i * 0.02),
        );
      canvas.drawPath(
        path,
        arcPaint..color = Colors.white.withValues(alpha: 0.18 + phase * 0.58),
      );
    }

    final filePhase = Curves.easeInOut.transform(progress);
    final fileCenter = Offset.lerp(
      Offset(size.width * 0.27, size.height * 0.34),
      Offset(size.width * 0.72, size.height * 0.38),
      filePhase,
    )!;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: fileCenter, width: 42, height: 52),
        const Radius.circular(9),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.86),
    );
  }

  void _paintFileStack(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.36);
    final trayPaint = Paint()..color = Colors.white.withValues(alpha: 0.18);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: center.translate(0, 76), width: 240, height: 74),
        const Radius.circular(28),
      ),
      trayPaint,
    );

    for (var i = 0; i < 5; i++) {
      final lift = math.sin((progress + i * 0.12) * math.pi * 2) * 8;
      final offset = Offset((i - 2) * 22.0, i * -10.0 + lift);
      final rect = Rect.fromCenter(
        center: center + offset,
        width: 84,
        height: 106,
      );
      final paint = Paint()
        ..color = Colors.white.withValues(alpha: 0.34 + i * 0.08);
      canvas.save();
      canvas.translate(rect.center.dx, rect.center.dy);
      canvas.rotate((i - 2) * 0.06);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset.zero, width: rect.width, height: rect.height),
          const Radius.circular(14),
        ),
        paint,
      );
      canvas.drawRect(
        Rect.fromLTWH(-28, -28, 56, 7),
        Paint()..color = Colors.white.withValues(alpha: 0.38),
      );
      canvas.restore();
    }
  }

  void _paintProof(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.34);
    final receipt = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: 230, height: 260),
      const Radius.circular(28),
    );
    canvas.drawRRect(
      receipt,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.18)
        ..style = PaintingStyle.fill,
    );

    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.54)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8;
    for (var i = 0; i < 5; i++) {
      final y = center.dy - 60 + i * 34;
      canvas.drawLine(
        Offset(center.dx - 68, y),
        Offset(center.dx + 68 - i * 9, y),
        linePaint,
      );
    }

    final checkPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.88)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 12;
    final checkCenter = center.translate(0, -106);
    canvas.drawCircle(
      checkCenter,
      44 + math.sin(progress * math.pi * 2) * 3,
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );
    canvas.drawPath(
      Path()
        ..moveTo(checkCenter.dx - 20, checkCenter.dy + 2)
        ..lineTo(checkCenter.dx - 4, checkCenter.dy + 18)
        ..lineTo(checkCenter.dx + 24, checkCenter.dy - 18),
      checkPaint,
    );

    final orbitPaint = Paint()..color = Colors.white.withValues(alpha: 0.36);
    for (var i = 0; i < 8; i++) {
      final angle = progress * math.pi * 2 + i * math.pi * 2 / 8;
      canvas.drawCircle(
        checkCenter + Offset(math.cos(angle), math.sin(angle)) * 72,
        4,
        orbitPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant OnboardingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.data != data;
}

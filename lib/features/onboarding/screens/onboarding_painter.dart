import 'dart:math' as math;
import 'package:flutter/material.dart';

enum OnboardingIllustrationKind { arcs, nodes, shield }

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
      case OnboardingIllustrationKind.arcs:
        _paintArcs(canvas, size);
        break;
      case OnboardingIllustrationKind.nodes:
        _paintNodes(canvas, size);
        break;
      case OnboardingIllustrationKind.shield:
        _paintShield(canvas, size);
        break;
    }
  }

  void _paintArcs(Canvas canvas, Size size) {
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
          arcPaint
            ..color = Colors.white.withValues(alpha: 0.18 + phase * 0.58));
    }
  }

  void _paintNodes(Canvas canvas, Size size) {
    final nodes = List.generate(9, (index) {
      final angle = index * math.pi * 2 / 9 + progress * math.pi * 0.3;
      final radius = size.shortestSide * (0.18 + (index % 3) * 0.06);
      return Offset(
        size.width / 2 + math.cos(angle) * radius,
        size.height * 0.34 + math.sin(angle) * radius,
      );
    });
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..strokeWidth = 2;
    for (var i = 0; i < nodes.length; i++) {
      canvas.drawLine(nodes[i], nodes[(i + 2) % nodes.length], linePaint);
    }
    final nodePaint = Paint()..color = Colors.white.withValues(alpha: 0.72);
    for (final node in nodes) {
      canvas.drawCircle(node, 7, nodePaint);
    }
  }

  void _paintShield(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.34);
    final shield = Path()
      ..moveTo(center.dx, center.dy - 108)
      ..lineTo(center.dx + 92, center.dy - 58)
      ..quadraticBezierTo(
          center.dx + 76, center.dy + 86, center.dx, center.dy + 128)
      ..quadraticBezierTo(
          center.dx - 76, center.dy + 86, center.dx - 92, center.dy - 58)
      ..close();
    canvas.drawPath(
      shield,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.16)
        ..style = PaintingStyle.fill,
    );
    final glyphPaint = Paint()..color = Colors.white.withValues(alpha: 0.58);
    for (var i = 0; i < 12; i++) {
      final angle = progress * math.pi * 2 + i * math.pi * 2 / 12;
      final point = Offset(
        center.dx + math.cos(angle) * 116,
        center.dy + math.sin(angle) * 116,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: point, width: 24, height: 30),
          const Radius.circular(6),
        ),
        glyphPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant OnboardingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.data != data;
}

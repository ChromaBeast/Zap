import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ZapDiscoverySweepPainter extends CustomPainter {
  const ZapDiscoverySweepPainter({
    required this.progress,
    required this.color,
  });

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * progress;
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          color.withValues(alpha: 0),
          color.withValues(alpha: 0.18),
          color.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromLTWH(0, y - 18, size.width, 36));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, y - 18, size.width, 36),
        const Radius.circular(ZapTokens.r20),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant ZapDiscoverySweepPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

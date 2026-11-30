import 'package:material_ui/material_ui.dart';

/// Paints the dashed rounded outline used by the Browse files zone.
class DashedDropBorder extends CustomPainter {
  const DashedDropBorder({
    required this.color,
    this.radius = 20,
    this.dash = 8,
    this.gap = 6,
    this.strokeWidth = 1.5,
  });

  final Color color;
  final double radius;
  final double dash;
  final double gap;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = strokeWidth / 2;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
          inset, inset, size.width - strokeWidth, size.height - strokeWidth),
      Radius.circular(radius),
    );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    for (final metric in (Path()..addRRect(rrect)).computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dash).clamp(0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(DashedDropBorder oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

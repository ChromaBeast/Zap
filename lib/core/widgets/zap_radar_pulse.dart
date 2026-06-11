import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ZapRadarMarker {
  const ZapRadarMarker({
    required this.position,
    required this.label,
    this.color = ZapTokens.signalBlue,
    this.avatar,
  });

  /// Normalized radar position from -1 to 1 on each axis.
  final Offset position;
  final String label;
  final Color color;
  final Widget? avatar;
}

class ZapRadarPulse extends StatefulWidget {
  final bool active;
  final Color color;
  final int ringCount;
  final double size;
  final List<ZapRadarMarker> deviceMarkers;
  final bool showGrid;
  final bool showSweep;
  final bool showParticles;

  const ZapRadarPulse({
    super.key,
    this.active = true,
    this.color = ZapTokens.signalBlue,
    this.ringCount = 3,
    this.size = 48,
    this.deviceMarkers = const [],
    this.showGrid = true,
    this.showSweep = true,
    this.showParticles = true,
  });

  @override
  State<ZapRadarPulse> createState() => _ZapRadarPulseState();
}

class _ZapRadarPulseState extends State<ZapRadarPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: ZapMotion.pulseDuration,
    );
    _sync();
  }

  @override
  void didUpdateWidget(covariant ZapRadarPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.active) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = 0.2;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _RadarPulsePainter(
                  progress: _controller.value,
                  active: widget.active,
                  color: widget.color,
                  ringCount: widget.ringCount,
                  showGrid: widget.showGrid,
                  showSweep: widget.showSweep,
                  showParticles: widget.showParticles,
                  markers: widget.deviceMarkers,
                ),
              ),
            ),
            Center(
              child: Container(
                width: widget.size * 0.22,
                height: widget.size * 0.22,
                decoration: BoxDecoration(
                  color: widget.color,
                  shape: BoxShape.circle,
                  boxShadow: ZapTokens.glow(widget.color, widget.size * 0.28),
                ),
              ),
            ),
            ..._buildMarkers(context),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildMarkers(BuildContext context) {
    final radius = widget.size / 2;
    return widget.deviceMarkers.map((marker) {
      final dx = radius + marker.position.dx.clamp(-1.0, 1.0) * radius * 0.72;
      final dy = radius + marker.position.dy.clamp(-1.0, 1.0) * radius * 0.72;
      final appear = widget.active
          ? Curves.easeOutBack.transform(
              ((_controller.value + marker.position.distance / 2) % 1)
                  .clamp(0.0, 1.0),
            )
          : 1.0;
      final markerSize = (widget.size * 0.13).clamp(8.0, 18.0);
      return Positioned(
        left: dx - markerSize / 2,
        top: dy - markerSize / 2,
        child: Transform.scale(
          scale: 0.8 + (appear * 0.2),
          child: Semantics(
            label: marker.label,
            child: Container(
              width: markerSize,
              height: markerSize,
              decoration: BoxDecoration(
                color: marker.color,
                shape: BoxShape.circle,
                boxShadow: ZapTokens.glow(marker.color, markerSize),
              ),
              child: marker.avatar == null
                  ? null
                  : ClipOval(child: FittedBox(child: marker.avatar)),
            ),
          ),
        ),
      );
    }).toList(growable: false);
  }
}

class _RadarPulsePainter extends CustomPainter {
  const _RadarPulsePainter({
    required this.progress,
    required this.active,
    required this.color,
    required this.ringCount,
    required this.showGrid,
    required this.showSweep,
    required this.showParticles,
    required this.markers,
  });

  final double progress;
  final bool active;
  final Color color;
  final int ringCount;
  final bool showGrid;
  final bool showSweep;
  final bool showParticles;
  final List<ZapRadarMarker> markers;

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
    final angle = progress * math.pi * 2;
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
          active ? (progress + i / ringCount) % 1 : (i + 1) / ringCount;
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
      final phase = (progress + i / 7) % 1;
      final angle = (i * 1.9) + progress * math.pi * 2;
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
  bool shouldRepaint(covariant _RadarPulsePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.active != active ||
      oldDelegate.color != color ||
      oldDelegate.ringCount != ringCount ||
      oldDelegate.showGrid != showGrid ||
      oldDelegate.showSweep != showSweep ||
      oldDelegate.showParticles != showParticles ||
      oldDelegate.markers != markers;
}

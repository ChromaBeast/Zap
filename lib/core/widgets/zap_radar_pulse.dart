import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ZapRadarPulse extends StatefulWidget {
  final bool active;
  final Color color;
  final int ringCount;
  final double size;

  const ZapRadarPulse({
    super.key,
    this.active = true,
    this.color = ZapTokens.signalBlue,
    this.ringCount = 3,
    this.size = 48,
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
    _controller = AnimationController(vsync: this, duration: ZapMotion.glacial);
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
        builder: (context, _) => CustomPaint(
          painter: _RadarPulsePainter(
            progress: _controller.value,
            active: widget.active,
            color: widget.color,
            ringCount: widget.ringCount,
          ),
          child: Center(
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
        ),
      ),
    );
  }
}

class _RadarPulsePainter extends CustomPainter {
  const _RadarPulsePainter({
    required this.progress,
    required this.active,
    required this.color,
    required this.ringCount,
  });

  final double progress;
  final bool active;
  final Color color;
  final int ringCount;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.shortestSide / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (var i = 0; i < ringCount; i++) {
      final phase =
          active ? (progress + i / ringCount) % 1 : (i + 1) / ringCount;
      paint.color = color.withValues(alpha: active ? (1 - phase) * 0.34 : 0.20);
      canvas.drawCircle(center, maxRadius * phase, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPulsePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.active != active ||
      oldDelegate.color != color ||
      oldDelegate.ringCount != ringCount;
}

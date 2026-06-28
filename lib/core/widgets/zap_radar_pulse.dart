import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/radar_pulse_painter.dart';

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
    this.showGrid = false,
    this.showSweep = true,
    this.showParticles = false,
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
    final pulseSize = widget.size.roundToDouble();
    final centerCircleSize = (pulseSize * 0.22).roundToDouble();
    final glowRadius = (pulseSize * 0.28).roundToDouble();

    return SizedBox.square(
      dimension: pulseSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: RadarPulsePainter(
                animation: _controller,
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
              width: centerCircleSize,
              height: centerCircleSize,
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
                boxShadow: ZapTokens.glow(widget.color, glowRadius),
              ),
            ),
          ),
          ..._buildMarkers(context),
        ],
      ),
    );
  }

  List<Widget> _buildMarkers(BuildContext context) {
    final radius = widget.size / 2;
    return widget.deviceMarkers.map((marker) {
      final dx = (radius + marker.position.dx.clamp(-1.0, 1.0) * radius * 0.72).roundToDouble();
      final dy = (radius + marker.position.dy.clamp(-1.0, 1.0) * radius * 0.72).roundToDouble();
      final markerSize = ((widget.size * 0.13).clamp(8.0, 18.0)).roundToDouble();
      final left = (dx - markerSize / 2).roundToDouble();
      final top = (dy - markerSize / 2).roundToDouble();

      return Positioned(
        left: left,
        top: top,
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
      );
    }).toList(growable: false);
  }
}

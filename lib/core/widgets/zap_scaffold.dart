import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';

/// Screen shell for Zap pages with declarative ambient background rendering.
class ZapScaffold extends StatefulWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? fab;
  final Widget? bottomNavigationBar;
  final EdgeInsetsGeometry? padding;
  final bool extendBody;
  final bool safeArea;
  final AmbientMode ambient;
  final Color? ambientColor;
  final bool dynamicColor;

  const ZapScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.fab,
    this.bottomNavigationBar,
    this.padding,
    this.extendBody = false,
    this.safeArea = true,
    this.ambient = AmbientMode.breathe,
    this.ambientColor,
    this.dynamicColor = false,
  });

  @override
  State<ZapScaffold> createState() => _ZapScaffoldState();
}

class _ZapScaffoldState extends State<ZapScaffold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: widget.ambient == AmbientMode.pulse
          ? const Duration(seconds: 2)
          : const Duration(seconds: 8),
    );
    _syncAmbient();
  }

  @override
  void didUpdateWidget(covariant ZapScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ambient != widget.ambient) {
      _ambientController.duration = widget.ambient == AmbientMode.pulse
          ? const Duration(seconds: 2)
          : const Duration(seconds: 8);
    }
    _syncAmbient();
  }

  void _syncAmbient() {
    if (widget.ambient == AmbientMode.none) {
      _ambientController.stop();
      return;
    }
    if (!_ambientController.isAnimating) {
      _ambientController.repeat(reverse: widget.ambient == AmbientMode.pulse);
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.ambientColor ??
        (widget.dynamicColor ? ZapTokens.signalPurple : ZapTokens.signalBlue);

    Widget content = Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(color: ZapTokens.backgroundFor(context)),
          ),
        ),
        if (widget.ambient != AmbientMode.none)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _ambientController,
                builder: (context, _) => CustomPaint(
                  painter: _AmbientPainter(
                    mode: widget.ambient,
                    progress: _ambientController.value,
                    isDark: Theme.of(context).brightness == Brightness.dark,
                    baseColor: baseColor,
                  ),
                ),
              ),
            ),
          ),
        Padding(
          padding: widget.padding ?? const EdgeInsets.all(ZapTokens.space16),
          child: widget.body,
        ),
      ],
    );

    if (widget.safeArea) {
      content = SafeArea(child: content);
    }

    return Scaffold(
      extendBody: widget.extendBody,
      backgroundColor: ZapTokens.backgroundFor(context),
      appBar: widget.appBar,
      floatingActionButton: widget.floatingActionButton ?? widget.fab,
      bottomNavigationBar: widget.bottomNavigationBar,
      body: content,
    );
  }
}

class _AmbientPainter extends CustomPainter {
  const _AmbientPainter({
    required this.mode,
    required this.progress,
    required this.isDark,
    required this.baseColor,
  });

  final AmbientMode mode;
  final double progress;
  final bool isDark;
  final Color baseColor;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = switch (mode) {
      AmbientMode.pulse => 1 + (0.18 * progress),
      AmbientMode.particles => 1 + (0.04 * math.sin(progress * math.pi * 2)),
      AmbientMode.breathe => 1 + (0.08 * math.sin(progress * math.pi * 2)),
      AmbientMode.none => 1.0,
    };
    final opacityBase = isDark ? 0.16 : 0.10;
    final opacity = switch (mode) {
      AmbientMode.pulse => opacityBase + (0.04 * progress),
      AmbientMode.particles => opacityBase * 0.9,
      AmbientMode.breathe => opacityBase,
      AmbientMode.none => 0.0,
    };

    _paintWash(
      canvas,
      size,
      center: Offset(size.width * 0.28, size.height * 0.18),
      radius: size.longestSide * 0.72 * scale,
      color: baseColor.withValues(alpha: opacity),
    );

    if (mode != AmbientMode.pulse) {
      _paintWash(
        canvas,
        size,
        center: Offset(
          size.width * (0.82 + 0.05 * math.sin(progress * math.pi * 2)),
          size.height * 0.72,
        ),
        radius: size.longestSide * 0.56,
        color: ZapTokens.signalAmber.withValues(alpha: opacity * 0.72),
      );
    }

    if (mode == AmbientMode.particles) {
      _paintParticles(canvas, size, opacity);
    }
  }

  void _paintWash(
    Canvas canvas,
    Size size, {
    required Offset center,
    required double radius,
    required Color color,
  }) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color,
          color.withValues(alpha: color.a * 0.32),
          color.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawRect(Offset.zero & size, paint);
  }

  void _paintParticles(Canvas canvas, Size size, double opacity) {
    final paint = Paint()
      ..color = baseColor.withValues(alpha: opacity * 0.72)
      ..style = PaintingStyle.fill;
    for (var i = 0; i < 18; i++) {
      final t = (progress + i / 18) % 1;
      final x = size.width * ((i * 37 % 100) / 100);
      final y = size.height * t;
      canvas.drawCircle(Offset(x, y), 1.2 + (i % 3), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AmbientPainter oldDelegate) =>
      oldDelegate.mode != mode ||
      oldDelegate.progress != progress ||
      oldDelegate.isDark != isDark ||
      oldDelegate.baseColor != baseColor;
}

import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Animated logo + tagline shown above the auth card.
class ZapWordmark extends StatefulWidget {
  const ZapWordmark({super.key});

  @override
  State<ZapWordmark> createState() => _ZapWordmarkState();
}

class _ZapWordmarkState extends State<ZapWordmark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ring;

  @override
  void initState() {
    super.initState();
    _ring = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // An infinite decorative loop is exactly what reduced motion is asking to be
    // spared. Hold the ring at rest instead: the mark keeps its halo, minus the
    // pulse.
    if (AppMotion.isReduced(context)) {
      if (_ring.isAnimating) _ring.stop();
      _ring.value = 0;
    } else if (!_ring.isAnimating) {
      _ring.repeat();
    }
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _ring,
          builder: (context, child) {
            return CustomPaint(
              painter: _PulseRingPainter(
                progress: _ring.value,
                color: AppTokens.signalBlue,
              ),
              child: child,
            );
          },
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: AppTokens.glow(AppTokens.signalBlue, 48),
            ),
            child: Image.asset(
              'assets/icons/zap_logo_mark_transparent.png',
              width: 72,
              height: 72,
            ),
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        Text(
          'Zap',
          textAlign: TextAlign.center,
          style: AppTokens.displayMd.copyWith(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: AppTokens.textFor(context),
            letterSpacing: -1.2,
          ),
        ),
        const SizedBox(height: AppTokens.space4),
        Text(
          'Transfer at the speed of light',
          textAlign: TextAlign.center,
          style: AppTokens.label.copyWith(
            color: AppTokens.mutedTextFor(context),
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}

// ─── Pulsing ring painter ────────────────────────────────────────────────────

class _PulseRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _PulseRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.shortestSide / 2;

    // Two staggered rings for a breathing effect
    for (final offset in [0.0, 0.5]) {
      final t = ((progress + offset) % 1.0);
      final eased = Curves.easeOut.transform(t);
      final radius = baseRadius + eased * 28;
      final alpha = (1.0 - eased) * 0.35;

      if (alpha <= 0) continue;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = color.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PulseRingPainter old) =>
      old.progress != progress;
}

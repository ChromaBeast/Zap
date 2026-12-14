import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';

/// Shakes [child] sideways once each time [trigger] changes to a new value.
///
/// Exaggeration: a wrong passcode or a failed sign-in moves the whole field,
/// further than anything real would, so the eye goes straight to it. The shake
/// is a damped sine, three swings that settle in [AppMotion.shake].
///
/// A null [trigger] never shakes, so callers pass null while things are fine
/// and a fresh object (or a counter) for each failure. Under reduced motion
/// nothing moves; the error colour and text carry the message on their own.
class AppShake extends StatefulWidget {
  const AppShake({
    super.key,
    required this.trigger,
    required this.child,
    this.distance = 8,
    this.shakeOnMount = false,
  });

  final Object? trigger;
  final Widget child;

  /// Also shake when first built with a non-null [trigger]. For widgets that
  /// only appear because something failed, like an error banner.
  final bool shakeOnMount;

  /// Peak sideways travel in logical pixels.
  final double distance;

  /// Sideways offset at [t] (0 to 1) for a shake of [distance] pixels.
  static double offsetAt(double t, double distance) {
    if (t <= 0 || t >= 1) return 0;
    return math.sin(t * math.pi * 6) * distance * (1 - t);
  }

  @override
  State<AppShake> createState() => _AppShakeState();
}

class _AppShakeState extends State<AppShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.shake,
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduced motion switched on mid-shake: settle at rest straight away.
    if (_controller.isAnimating && AppMotion.isReduced(context)) {
      _controller.value = 0;
    }
    // Deferred from initState so the reduced-motion query is legal here.
    if (_started) return;
    _started = true;
    if (widget.shakeOnMount && widget.trigger != null) _shake();
  }

  @override
  void didUpdateWidget(covariant AppShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    final trigger = widget.trigger;
    if (trigger == null || trigger == oldWidget.trigger) return;
    _shake();
  }

  void _shake() {
    if (AppMotion.isReduced(context)) return;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Transform.translate(
        offset: Offset(AppShake.offsetAt(_controller.value, widget.distance), 0),
        child: child,
      ),
      child: widget.child,
    );
  }
}

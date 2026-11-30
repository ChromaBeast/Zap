import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';

/// Staggered entrance animation that fades and slides a widget up.
///
/// Both halves are ease-out: an entrance that starts slow delays the exact
/// moment the user is looking at. Under reduced motion the slide is dropped and
/// the fade carries the entrance on its own.
class AppEntranceStagger extends StatefulWidget {
  final Widget child;
  final Duration delay;

  const AppEntranceStagger({
    super.key,
    required this.child,
    this.delay = Duration.zero,
  });

  @override
  State<AppEntranceStagger> createState() => _ZapEntranceStaggerState();
}

class _ZapEntranceStaggerState extends State<AppEntranceStagger>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _slideAnimation;
  late final Animation<double> _opacityAnimation;
  Timer? _visibilityFallbackTimer;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.normal,
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
      ),
    );

    _slideAnimation = Tween<double>(begin: 24.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: AppMotion.emphasizedOut,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Deferred from initState so the reduced-motion query is legal here.
    if (_started) return;
    _started = true;
    _startAnimation(AppMotion.staggerFor(context, widget.delay));
  }

  void _startAnimation(Duration delay) {
    final totalDuration = delay + AppMotion.normal;
    _visibilityFallbackTimer =
        Timer(totalDuration + const Duration(milliseconds: 120), () {
      if (mounted && !_controller.isCompleted) {
        _controller.value = 1.0;
      }
    });

    if (delay == Duration.zero) {
      _controller.forward();
      return;
    }

    Future<void>.delayed(delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _visibilityFallbackTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.isReduced(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final faded = Opacity(
          opacity: _opacityAnimation.value,
          child: child,
        );
        if (reduced) return faded;
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: faded,
        );
      },
      child: widget.child,
    );
  }
}

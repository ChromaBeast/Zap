import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';

/// Staggered entrance animation that fades and slides a widget up.
///
/// Uses [AppMotion.spring] curve for the slide-up physics and custom delay.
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
        curve: const Interval(0.0, 0.65, curve: Curves.easeIn),
      ),
    );

    _slideAnimation = Tween<double>(begin: 24.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: AppMotion.spring,
      ),
    );

    _startAnimation();
  }

  void _startAnimation() {
    final totalDuration = widget.delay + AppMotion.normal;
    _visibilityFallbackTimer =
        Timer(totalDuration + const Duration(milliseconds: 120), () {
      if (mounted && !_controller.isCompleted) {
        _controller.value = 1.0;
      }
    });

    if (widget.delay == Duration.zero) {
      _controller.forward();
      return;
    }

    Future<void>.delayed(widget.delay, () {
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacityAnimation.value,
          child: Transform.translate(
            offset: Offset(0, _slideAnimation.value),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'app_ambient_painter.dart';

/// Lightweight ambient-background container for tab pages embedded inside
/// a parent [Scaffold] (e.g. [MainScreen]).
///
/// Unlike [AppScaffold], this does **not** create its own [Scaffold], avoiding
/// the nested-scaffold sizing bug.  Use this for every tab body inside the
/// main navigation shell.
class AppPageBody extends StatefulWidget {
  final Widget child;
  final AmbientMode ambient;
  final Color? ambientColor;
  final EdgeInsetsGeometry padding;
  final bool useSafeArea;

  const AppPageBody({
    super.key,
    required this.child,
    this.ambient = AmbientMode.breathe,
    this.ambientColor,
    this.padding = EdgeInsets.zero,
    this.useSafeArea = true,
  });

  @override
  State<AppPageBody> createState() => _ZapPageBodyState();
}

class _ZapPageBodyState extends State<AppPageBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.ambient == AmbientMode.pulse
          ? const Duration(seconds: 2)
          : const Duration(seconds: 8),
    );
    _syncAmbient();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAmbient();
  }

  @override
  void didUpdateWidget(covariant AppPageBody old) {
    super.didUpdateWidget(old);
    if (old.ambient != widget.ambient) {
      _controller.duration = widget.ambient == AmbientMode.pulse
          ? const Duration(seconds: 2)
          : const Duration(seconds: 8);
    }
    _syncAmbient();
  }

  void _syncAmbient() {
    final shouldRun =
        widget.ambient != AmbientMode.none && !AppMotion.isReduced(context);
    if (!shouldRun) {
      if (_controller.isAnimating) _controller.stop();
      _controller.value = 0;
      return;
    }
    if (!_controller.isAnimating) {
      _controller.repeat(reverse: widget.ambient == AmbientMode.pulse);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.ambientColor ?? Theme.of(context).colorScheme.primary;

    Widget body = Padding(padding: widget.padding, child: widget.child);
    if (widget.useSafeArea) body = SafeArea(child: body);

    return Stack(
      fit: StackFit.expand,
      children: [
        if (widget.ambient != AmbientMode.none)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                painter: AppAmbientPainter(
                  mode: widget.ambient,
                  progress: _controller.value,
                  isDark: Theme.of(context).brightness == Brightness.dark,
                  baseColor: baseColor,
                ),
              ),
            ),
          ),
        body,
      ],
    );
  }
}

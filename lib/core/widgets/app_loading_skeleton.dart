import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Lightweight shimmer-style loading placeholder.
///
/// Props: `width`, `height`, `radius`, and optional `margin`.
///
/// The placeholder itself is silent to screen readers: wrap a group of
/// skeletons in one `Semantics(liveRegion: true, label: 'Loading…')` (see
/// `ChecklistSkeleton`) so the busy state is announced once.
///
/// Example:
/// ```dart
/// const AppLoadingSkeleton(height: 72)
/// ```
class AppLoadingSkeleton extends StatefulWidget {
  final double? width;
  final double height;
  final double radius;
  final EdgeInsetsGeometry? margin;

  const AppLoadingSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius = AppTokens.radiusMd,
    this.margin,
  });

  @override
  State<AppLoadingSkeleton> createState() => _ZapLoadingSkeletonState();
}

class _ZapLoadingSkeletonState extends State<AppLoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.glacial + AppMotion.normal,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduced motion: a still placeholder instead of a sweeping highlight.
    AppMotion.loopUnlessReduced(context, _controller, restValue: 0.5);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = AppTokens.cardFor(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          margin: widget.margin,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: const [0.1, 0.5, 0.90],
              colors: [
                base,
                AppTokens.subtleBorderFor(context),
                base,
              ],
              transform: _SlidingGradientTransform(_controller.value),
            ),
          ),
        );
      },
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform(this.progress);

  final double progress;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * (progress * 2 - 1), 0, 0);
  }
}

import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';

/// Lightweight shimmer-style loading placeholder.
///
/// Props: `width`, `height`, `radius`, and optional `margin`.
///
/// Example:
/// ```dart
/// const ZapLoadingSkeleton(height: 72)
/// ```
class ZapLoadingSkeleton extends StatefulWidget {
  final double? width;
  final double height;
  final double radius;
  final EdgeInsetsGeometry? margin;

  const ZapLoadingSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius = ZapTokens.radiusMd,
    this.margin,
  });

  @override
  State<ZapLoadingSkeleton> createState() => _ZapLoadingSkeletonState();
}

class _ZapLoadingSkeletonState extends State<ZapLoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: ZapMotion.glacial + ZapMotion.normal,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = ZapTokens.elevatedFor(context);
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
                ZapTokens.cardFor(context).withValues(alpha: 0.65),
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

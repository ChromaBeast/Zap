import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

class AppGlassCard extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final EdgeInsetsGeometry? padding;

  /// Defaults to [AppTokens.r16]. Override to match a surrounding radius scale.
  final double? borderRadius;

  /// Paints a heavier top edge in this colour, so the surface reads as a lit
  /// material rather than a flat panel. The other three edges stay hairline.
  final Color? accentBorderTop;

  const AppGlassCard({
    super.key,
    required this.child,
    this.blur = 18,
    this.opacity = 0.72,
    this.padding,
    this.borderRadius,
    this.accentBorderTop,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final radius = BorderRadius.circular(borderRadius ?? AppTokens.r16);
    final edge = BorderSide(
      color: isDark
          ? Colors.white.withValues(alpha: 0.08)
          : Colors.white.withValues(alpha: 0.6),
      width: 1,
    );
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding ?? const EdgeInsets.all(AppTokens.space16),
          decoration: BoxDecoration(
            color: AppTokens.cardFor(context).withValues(alpha: opacity),
            borderRadius: radius,
            border: accentBorderTop == null
                ? Border.fromBorderSide(edge)
                : Border(
                    top: BorderSide(color: accentBorderTop!, width: 2),
                    left: edge,
                    right: edge,
                    bottom: edge,
                  ),
          ),
          child: child,
        ),
      ),
    );
  }
}

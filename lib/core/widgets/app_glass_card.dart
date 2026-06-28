import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

class AppGlassCard extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final EdgeInsetsGeometry? padding;

  const AppGlassCard({
    super.key,
    required this.child,
    this.blur = 18,
    this.opacity = 0.72,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTokens.r16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding ?? const EdgeInsets.all(AppTokens.space16),
          decoration: BoxDecoration(
            color: AppTokens.cardFor(context).withValues(alpha: opacity),
            borderRadius: BorderRadius.circular(AppTokens.r16),
          ),
          child: child,
        ),
      ),
    );
  }
}

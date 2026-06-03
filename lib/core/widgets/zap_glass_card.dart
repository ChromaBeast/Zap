import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ZapGlassCard extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final EdgeInsetsGeometry? padding;

  const ZapGlassCard({
    super.key,
    required this.child,
    this.blur = 18,
    this.opacity = 0.72,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(ZapTokens.r16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding ?? const EdgeInsets.all(ZapTokens.space16),
          decoration: BoxDecoration(
            color: ZapTokens.cardFor(context).withValues(alpha: opacity),
            borderRadius: BorderRadius.circular(ZapTokens.r16),
          ),
          child: child,
        ),
      ),
    );
  }
}

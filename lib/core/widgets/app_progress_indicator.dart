import 'package:flutter/material.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Modern circular progress indicator with rounded stroke caps and subtle track.
class AppProgressIndicator extends StatelessWidget {
  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? trackColor;
  final double? value;
  final bool wavy;

  const AppProgressIndicator({
    super.key,
    this.size = 24,
    this.strokeWidth = 2.5,
    this.color,
    this.trackColor,
    this.value,
    this.wavy = false,
  });

  /// Compact spinner suited for buttons and inline text (18px).
  const AppProgressIndicator.small({
    super.key,
    this.strokeWidth = 2.2,
    this.color,
    this.trackColor,
    this.value,
    this.wavy = false,
  }) : size = 18;

  /// Large spinner for full-screen loading states (44px).
  const AppProgressIndicator.large({
    super.key,
    this.strokeWidth = 3.5,
    this.color,
    this.trackColor,
    this.value,
    this.wavy = false,
  }) : size = 44;

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppTokens.signalBlue;
    final bgTrack = trackColor ?? activeColor.withValues(alpha: 0.15);

    if (wavy) {
      return M3EProgressIndicator.circularWavy(
        value: value,
        size: size,
        strokeWidth: strokeWidth,
        trackStrokeWidth: strokeWidth,
        color: activeColor,
        trackColor: bgTrack,
      );
    }

    return M3EProgressIndicator.circular(
      value: value,
      size: size,
      strokeWidth: strokeWidth,
      trackStrokeWidth: strokeWidth,
      color: activeColor,
      trackColor: bgTrack,
    );
  }
}

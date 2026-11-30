import 'package:material_ui/material_ui.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/l10n/app_copy.dart';

/// Modern circular progress indicator with rounded stroke caps and subtle track.
class AppProgressIndicator extends StatelessWidget {
  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? trackColor;
  final double? value;
  final bool wavy;

  /// Spoken instead of the indicator's raw percentage. Defaults to "Loading…"
  /// for indeterminate spinners.
  final String? semanticsLabel;

  const AppProgressIndicator({
    super.key,
    this.size = 24,
    this.strokeWidth = 2.5,
    this.color,
    this.trackColor,
    this.value,
    this.wavy = false,
    this.semanticsLabel,
  });

  /// Compact spinner suited for buttons and inline text (18px).
  const AppProgressIndicator.small({
    super.key,
    this.strokeWidth = 2.2,
    this.color,
    this.trackColor,
    this.value,
    this.wavy = false,
    this.semanticsLabel,
  }) : size = 18;

  /// Large spinner for full-screen loading states (44px).
  const AppProgressIndicator.large({
    super.key,
    this.strokeWidth = 3.5,
    this.color,
    this.trackColor,
    this.value,
    this.wavy = false,
    this.semanticsLabel,
  }) : size = 44;

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppTokens.signalBlue;
    final bgTrack = trackColor ?? activeColor.withValues(alpha: 0.15);

    final progress = value;
    return Semantics(
      label: semanticsLabel ?? AppCopy.text('uic4e2f181'),
      value: progress == null ? null : '${(progress * 100).round()}%',
      excludeSemantics: true,
      child: _indicator(activeColor, bgTrack),
    );
  }

  Widget _indicator(Color activeColor, Color bgTrack) {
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

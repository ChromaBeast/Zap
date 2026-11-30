import 'package:material_ui/material_ui.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:zap/core/theme/app_tokens.dart';

class AppProgressBar extends StatelessWidget {
  final double value;
  final Color? color;
  final Color? backgroundColor;
  final double height;
  final String? label;
  final bool animate;
  final bool wavy;

  const AppProgressBar({
    super.key,
    required this.value,
    this.color,
    this.backgroundColor,
    this.height = 8,
    this.label,
    this.animate = true,
    this.wavy = false,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? Theme.of(context).colorScheme.primary;
    final inactiveColor = backgroundColor ?? AppTokens.elevatedFor(context);
    final clamped = value.clamp(0.0, 1.0);

    if (wavy) {
      return M3EProgressIndicator.linearWavy(
        value: clamped,
        color: activeColor,
        trackColor: inactiveColor,
        strokeWidth: height,
        trackStrokeWidth: height,
        semanticsLabel: label ?? 'Progress',
      );
    }

    return M3EProgressIndicator.linear(
      value: clamped,
      color: activeColor,
      trackColor: inactiveColor,
      strokeWidth: height,
      trackStrokeWidth: height,
      semanticsLabel: label ?? 'Progress',
    );
  }
}

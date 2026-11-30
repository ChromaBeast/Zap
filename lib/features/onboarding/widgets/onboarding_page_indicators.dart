import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Page dots: the active page stretches to a 24x8 pill in the page tone.
class OnboardingPageIndicators extends StatelessWidget {
  const OnboardingPageIndicators({
    super.key,
    required this.count,
    required this.scrollOffset,
    required this.accentColor,
    this.alignment = MainAxisAlignment.center,
  });

  final int count;
  final double scrollOffset;
  final Color accentColor;
  final MainAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final inactiveColor = AppTokens.borderFor(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: alignment,
      children: List.generate(count, (index) {
        final distance = (scrollOffset - index).abs();
        final factor = (1.0 - distance).clamp(0.0, 1.0);
        final color =
            Color.lerp(inactiveColor, accentColor, factor) ?? inactiveColor;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: 8.0 + 16.0 * factor,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppTokens.rFull),
          ),
        );
      }),
    );
  }
}

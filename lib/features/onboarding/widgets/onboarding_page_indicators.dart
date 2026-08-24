import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Smooth animated dots indicator for onboarding.
class OnboardingPageIndicators extends StatelessWidget {
  const OnboardingPageIndicators({
    super.key,
    required this.count,
    required this.scrollOffset,
    required this.accentColor,
  });

  final int count;
  final double scrollOffset;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final inactiveColor = AppTokens.mutedTextFor(context).withValues(alpha: 0.25);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final distance = (scrollOffset - index).abs();
        final factor = (1.0 - distance).clamp(0.0, 1.0);
        final color = Color.lerp(inactiveColor, accentColor, factor) ?? inactiveColor;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 8.0 + 20.0 * factor,
          height: 6,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppTokens.rFull),
            boxShadow: factor > 0.3
                ? [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.35 * factor),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }
}

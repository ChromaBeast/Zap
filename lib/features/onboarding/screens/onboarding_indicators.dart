import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Page dots for the onboarding pager.
///
/// Width, colour and glow are read straight off the scroll position, so they
/// track the finger. The previous version put a 220ms [AnimatedContainer] on top
/// of the same scroll-driven values, so the tween was always chasing a target
/// the gesture had already moved.
class OnboardingPageIndicators extends StatelessWidget {
  const OnboardingPageIndicators({
    super.key,
    required this.count,
    required this.scrollOffset,
  });

  final int count;
  final double scrollOffset;

  @override
  Widget build(BuildContext context) {
    const activeColor = AppTokens.signalBlue;
    final inactiveColor = AppTokens.signalBlue.withValues(alpha: 0.25);
    final current = scrollOffset.round().clamp(0, count - 1) + 1;

    return Semantics(
      container: true,
      label: 'Page $current of $count',
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(count, (index) {
            final distance = (scrollOffset - index).abs();
            final factor = (1.0 - distance).clamp(0.0, 1.0);
            final color =
                Color.lerp(inactiveColor, activeColor, factor) ?? inactiveColor;

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 8.0 + 24.0 * factor,
              height: 6,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(AppTokens.rFull),
                // Ramped with the same factor instead of switching on at 0.5,
                // which made the glow pop mid-swipe.
                boxShadow: factor <= 0
                    ? null
                    : [
                        BoxShadow(
                          color: activeColor.withValues(alpha: 0.4 * factor),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
            );
          }),
        ),
      ),
    );
  }
}

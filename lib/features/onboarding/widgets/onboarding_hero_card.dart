import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/onboarding/models/onboarding_page_data.dart';
import 'package:zap/features/onboarding/widgets/onboarding_badge_pill.dart';
import 'package:zap/features/onboarding/widgets/onboarding_hero_graphics.dart';

/// Central rounded illustration card with animated floating badge pills.
class OnboardingHeroCard extends StatelessWidget {
  const OnboardingHeroCard({
    super.key,
    required this.data,
    required this.animationProgress,
  });

  final OnboardingPageData data;
  final double animationProgress;

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final cardBg = isDark
        ? const Color(0xFF14141E)
        : const Color(0xFFF4F6FB);
    final cardBorder = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth * 0.76).clamp(200.0, 260.0);
        final cardHeight = (constraints.maxHeight * 0.72).clamp(180.0, 240.0);

        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Ambient glowing backlight
            Container(
              width: cardWidth * 0.85,
              height: cardHeight * 0.85,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: data.accent.withValues(alpha: isDark ? 0.22 : 0.15),
                    blurRadius: 36,
                    spreadRadius: 4,
                  ),
                ],
              ),
            ),
            // Main rounded card
            Container(
              width: cardWidth,
              height: cardHeight,
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: cardBorder, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: OnboardingHeroGraphic(
                  kind: data.stepKind,
                  accentColor: data.accent,
                  progress: animationProgress,
                ),
              ),
            ),
            // Floating badges surrounding the card
            ...data.badges.map(
              (badge) => Align(
                alignment: badge.alignment,
                child: OnboardingBadgePill(
                  badge: badge,
                  accentColor: data.accent,
                  animationProgress: animationProgress,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

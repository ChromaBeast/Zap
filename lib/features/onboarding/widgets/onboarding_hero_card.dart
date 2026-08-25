import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/onboarding/models/onboarding_page_data.dart';
import 'package:zap/features/onboarding/widgets/onboarding_badge_pill.dart';
import 'package:zap/features/onboarding/widgets/previews/onboarding_discovery_preview.dart';
import 'package:zap/features/onboarding/widgets/previews/onboarding_files_preview.dart';
import 'package:zap/features/onboarding/widgets/previews/onboarding_transfer_preview.dart';
import 'package:zap/features/onboarding/widgets/previews/onboarding_security_preview.dart';

/// Central rounded illustration card with authentic UI preview and layered floating badges.
class OnboardingHeroCard extends StatelessWidget {
  const OnboardingHeroCard({
    super.key,
    required this.data,
    required this.animationProgress,
  });

  final OnboardingPageData data;
  final double animationProgress;

  Widget _buildPreview() {
    switch (data.stepKind) {
      case OnboardingStepKind.discover:
        return OnboardingDiscoveryPreview(accentColor: data.accent, progress: animationProgress);
      case OnboardingStepKind.files:
        return OnboardingFilesPreview(accentColor: data.accent, progress: animationProgress);
      case OnboardingStepKind.transfer:
        return OnboardingTransferPreview(accentColor: data.accent, progress: animationProgress);
      case OnboardingStepKind.verified:
        return OnboardingSecurityPreview(accentColor: data.accent, progress: animationProgress);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final cardBg = isDark ? const Color(0xFF161513) : const Color(0xFFEBE8E1);
    final cardBorder = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.black.withValues(alpha: 0.08);

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth * 0.74).clamp(220.0, 280.0);
        final cardHeight = (constraints.maxHeight * 0.74).clamp(190.0, 240.0);

        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Soft ambient backglow
            Container(
              width: cardWidth * 0.9,
              height: cardHeight * 0.9,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(36),
                boxShadow: [
                  BoxShadow(
                    color: data.accent.withValues(alpha: isDark ? 0.22 : 0.12),
                    blurRadius: 36,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
            // Solid rounded card frame
            Container(
              width: cardWidth,
              height: cardHeight,
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: cardBorder, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: _buildPreview(),
              ),
            ),
            // Floating badge pills and emoji stickers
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

import 'package:flutter/material.dart';
import 'package:zap/features/onboarding/models/onboarding_page_data.dart';
import 'package:zap/features/onboarding/widgets/onboarding_hero_graphics_discover.dart';
import 'package:zap/features/onboarding/widgets/onboarding_hero_graphics_transfer.dart';

/// Dispatches and renders the central illustration graphic for a given step.
class OnboardingHeroGraphic extends StatelessWidget {
  const OnboardingHeroGraphic({
    super.key,
    required this.kind,
    required this.accentColor,
    required this.progress,
  });

  final OnboardingStepKind kind;
  final Color accentColor;
  final double progress;

  @override
  Widget build(BuildContext context) {
    switch (kind) {
      case OnboardingStepKind.discover:
        return DiscoverGraphic(accentColor: accentColor, progress: progress);
      case OnboardingStepKind.files:
        return FilesGraphic(accentColor: accentColor, progress: progress);
      case OnboardingStepKind.transfer:
        return TransferGraphic(accentColor: accentColor, progress: progress);
      case OnboardingStepKind.verified:
        return VerifiedGraphic(accentColor: accentColor, progress: progress);
    }
  }
}

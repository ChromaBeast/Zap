import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/onboarding/models/onboarding_page_data.dart';
import 'package:zap/features/onboarding/widgets/onboarding_tone.dart';
import 'package:zap/features/onboarding/widgets/previews/onboarding_discovery_preview.dart';
import 'package:zap/features/onboarding/widgets/previews/onboarding_files_preview.dart';
import 'package:zap/features/onboarding/widgets/previews/onboarding_transfer_preview.dart';
import 'package:zap/features/onboarding/widgets/previews/onboarding_security_preview.dart';

/// Tinted 28-radius panel holding the page's product preview.
class OnboardingHeroCard extends StatelessWidget {
  const OnboardingHeroCard({
    super.key,
    required this.data,
    required this.animationProgress,
  });

  final OnboardingPageData data;
  final Animation<double> animationProgress;

  Widget _buildPreview(BuildContext context, double progress) {
    // Previews sit on a white card in light mode: draw with the AA tone.
    final accent = onboardingTone(context, data.accent);
    switch (data.stepKind) {
      case OnboardingStepKind.discover:
        return OnboardingDiscoveryPreview(
            accentColor: accent, progress: progress);
      case OnboardingStepKind.files:
        return OnboardingFilesPreview(accentColor: accent, progress: progress);
      case OnboardingStepKind.transfer:
        return OnboardingTransferPreview(
            accentColor: accent, progress: progress);
      case OnboardingStepKind.verified:
        return OnboardingSecurityPreview(
            accentColor: accent, progress: progress);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: onboardingTint(context, data.accent),
        borderRadius: BorderRadius.circular(AppTokens.r28),
      ),
      padding: const EdgeInsets.all(AppTokens.space12),
      child: Center(
        // The preview is an illustration drawn on a fixed 320x240 canvas and
        // scaled as a whole by the FittedBox, so its mockup text ignores the
        // system text size; the page's real title and description still scale.
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 320,
            height: 240,
            // Only the preview repaints each frame; the surrounding panel
            // and the page copy stay out of the animation's rebuilds.
            child: MediaQuery.withNoTextScaling(
              child: AnimatedBuilder(
                animation: animationProgress,
                builder: (context, _) =>
                    _buildPreview(context, animationProgress.value),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

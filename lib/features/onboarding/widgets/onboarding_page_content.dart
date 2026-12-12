import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/onboarding/models/onboarding_page_data.dart';
import 'package:zap/features/onboarding/widgets/onboarding_analytics_toggle.dart';
import 'package:zap/features/onboarding/widgets/onboarding_badge_pill.dart';
import 'package:zap/features/onboarding/widgets/onboarding_hero_card.dart';

/// One phone onboarding page: preview panel, feature chips, title and copy.
class OnboardingPageContent extends StatelessWidget {
  const OnboardingPageContent({
    super.key,
    required this.data,
    required this.animationProgress,
  });

  final OnboardingPageData data;
  final Animation<double> animationProgress;

  @override
  Widget build(BuildContext context) {
    final isLast = data.stepKind == OnboardingStepKind.verified;
    // The preview scales (FittedBox), so give it less room on short screens
    // and at large text sizes, keeping the feature chips above the fold.
    // The last page also carries the analytics consent switch, which must be
    // visible without scrolling: its preview is smaller and its feature chips
    // (which repeat the description) are left out.
    final maxHero = isLast ? 200.0 : 290.0;
    final heroShare = isLast ? 0.25 : 0.4;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final heroHeight =
        (MediaQuery.sizeOf(context).height * heroShare / textScale)
            .clamp(isLast ? 120.0 : 140.0, maxHero);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.space20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppTokens.space4),
              SizedBox(
                height: heroHeight,
                child: ExcludeSemantics(
                  child: MediaQuery.withNoTextScaling(
                    child: OnboardingHeroCard(
                      data: data,
                      animationProgress: animationProgress,
                    ),
                  ),
                ),
              ),
              if (!isLast) ...[
                const SizedBox(height: AppTokens.space16),
                OnboardingBadgeRow(data: data),
              ],
              const SizedBox(height: AppTokens.space32),
              Semantics(
                header: true,
                child: Text(
                  data.title,
                  textAlign: TextAlign.center,
                  style: AppTokens.displayLg.copyWith(
                    letterSpacing: AppTokens.trackingTight,
                    color: AppTokens.textFor(context),
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.space12),
              Text(
                data.description,
                textAlign: TextAlign.center,
                style: AppTokens.body.copyWith(
                  color: AppTokens.mutedTextFor(context),
                ),
              ),
              if (isLast) ...[
                const SizedBox(height: AppTokens.space16),
                const OnboardingAnalyticsToggle(),
              ],
              const SizedBox(height: AppTokens.space16),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/onboarding/models/onboarding_page_data.dart';
import 'package:zap/features/onboarding/widgets/onboarding_badge_pill.dart';
import 'package:zap/features/onboarding/widgets/onboarding_hero_card.dart';

/// One desktop onboarding page: preview panel on the left, copy on the right.
class OnboardingDesktopPage extends StatelessWidget {
  const OnboardingDesktopPage({
    super.key,
    required this.data,
    required this.animationProgress,
    this.trailing,
  });

  final OnboardingPageData data;
  final Animation<double> animationProgress;

  /// Extra content under the chips (the analytics toggle on the last page).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ExcludeSemantics(
            child: MediaQuery.withNoTextScaling(
              child: OnboardingHeroCard(
                data: data,
                animationProgress: animationProgress,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppTokens.space48),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        data.title,
                        style: AppTokens.hero.copyWith(
                          height: 1.1,
                          letterSpacing: AppTokens.trackingTight,
                          color: AppTokens.textFor(context),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space16),
                    Text(
                      data.description,
                      style: AppTokens.body.copyWith(
                        color: AppTokens.mutedTextFor(context),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space20),
                    OnboardingBadgeRow(
                      data: data,
                      alignment: WrapAlignment.start,
                    ),
                    if (trailing != null) ...[
                      const SizedBox(height: AppTokens.space20),
                      trailing!,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

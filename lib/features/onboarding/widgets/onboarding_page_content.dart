import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/onboarding/models/onboarding_page_data.dart';
import 'package:zap/features/onboarding/widgets/onboarding_hero_card.dart';

/// Single page layout: Hero Card in flexible space + Title and Subtitle.
class OnboardingPageContent extends StatelessWidget {
  const OnboardingPageContent({
    super.key,
    required this.data,
    required this.animationProgress,
  });

  final OnboardingPageData data;
  final double animationProgress;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      return SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.space24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Flexible Card Area
                SizedBox(
                  height: 280,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxHeight: 280,
                        maxWidth: 320,
                      ),
                      child: ExcludeSemantics(
                        child: MediaQuery.withNoTextScaling(
                          child: OnboardingHeroCard(
                            data: data,
                            animationProgress: animationProgress,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppTokens.space16),
                // Typography Section
                Text(
                  data.title,
                  textAlign: TextAlign.center,
                  style: AppTokens.titleLg.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 24,
                    letterSpacing: -0.5,
                    color: AppTokens.textFor(context),
                  ),
                ),
                const SizedBox(height: AppTokens.space8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: Text(
                    data.description,
                    textAlign: TextAlign.center,
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.mutedTextFor(context),
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: AppTokens.space12),
              ],
            ),
          ),
        ),
      );
    });
  }
}

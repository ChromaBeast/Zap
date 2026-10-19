import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/features/onboarding/widgets/onboarding_page_indicators.dart';

/// Bottom bar with indicators, primary continue CTA and checklist option.
class OnboardingBottomBar extends StatelessWidget {
  const OnboardingBottomBar({
    super.key,
    required this.pageCount,
    required this.pageIndex,
    required this.scrollOffset,
    required this.accentColor,
    required this.onNext,
    required this.onFinish,
    required this.onSetupChecklist,
  });

  final int pageCount;
  final int pageIndex;
  final double scrollOffset;
  final Color accentColor;
  final VoidCallback onNext;
  final VoidCallback onFinish;
  final VoidCallback onSetupChecklist;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLastPage = pageIndex == pageCount - 1;

    return Center(
        child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.space24,
                AppTokens.space12,
                AppTokens.space24,
                AppTokens.space24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Indicators
                  OnboardingPageIndicators(
                    count: pageCount,
                    scrollOffset: scrollOffset,
                    accentColor: accentColor,
                  ),
                  const SizedBox(height: AppTokens.space20),
                  // Primary CTA Button
                  AppButton(
                    label: isLastPage
                        ? (l10n?.onboardingFinish ?? AppCopy.text('uie83ca5ee'))
                        : (l10n?.onboardingContinue ??
                            AppCopy.text('uiab43d664')),
                    fullWidth: true,
                    onTap: isLastPage ? onFinish : onNext,
                  ),
                  // Setup Checklist Sub-action on last page
                  if (isLastPage) ...[
                    const SizedBox(height: AppTokens.space12),
                    AppButton(
                      label: l10n?.onboardingSetupChecklist ??
                          AppCopy.text('ui65f50b6b'),
                      variant: AppButtonVariant.ghost,
                      size: AppButtonSize.sm,
                      fullWidth: true,
                      foregroundColor: AppTokens.signalBlue,
                      onTap: onSetupChecklist,
                    ),
                  ],
                ],
              ),
            )));
  }
}

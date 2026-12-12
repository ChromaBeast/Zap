import 'package:zap/features/onboarding/widgets/onboarding_tone.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/features/onboarding/models/onboarding_page_data.dart';
import 'package:zap/features/onboarding/widgets/onboarding_analytics_toggle.dart';
import 'package:zap/features/onboarding/widgets/onboarding_bottom_bar.dart';
import 'package:zap/features/onboarding/widgets/onboarding_brand_pill.dart';
import 'package:zap/features/onboarding/widgets/onboarding_desktop_card.dart';
import 'package:zap/features/onboarding/widgets/onboarding_page_indicators.dart';

/// Wide-window onboarding: one centred 1040x560 card holding the pages, with
/// "Skip" top-right and the dots + primary action along the bottom.
class OnboardingDesktopView extends StatelessWidget {
  const OnboardingDesktopView({
    super.key,
    required this.pages,
    required this.pageIndex,
    required this.scrollOffset,
    required this.pageView,
    required this.onNext,
    required this.onFinish,
    this.onSetupChecklist,
  });

  final List<OnboardingPageData> pages;
  final int pageIndex;
  final ValueNotifier<double> scrollOffset;
  final Widget Function(Widget Function(OnboardingPageData, Animation<double>))
      pageView;
  final VoidCallback onNext;
  final VoidCallback onFinish;

  /// Null hides the action (signed-out users cannot open the checklist).
  final VoidCallback? onSetupChecklist;

  @override
  Widget build(BuildContext context) {
    final isLastPage = pageIndex == pages.length - 1;
    final accent = onboardingTone(context,
        pages.isNotEmpty ? pages[pageIndex].accent : AppTokens.signalBlue);

    return Scaffold(
      backgroundColor: AppTokens.cardFor(context),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.space32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040, maxHeight: 560),
              child: Container(
                padding: const EdgeInsets.all(AppTokens.space48),
                decoration: BoxDecoration(
                  color: AppTokens.elevatedSurfaceFor(context),
                  borderRadius: BorderRadius.circular(AppTokens.r24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 32,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: OnboardingSkipButton(
                        visible: !isLastPage,
                        onSkip: onFinish,
                      ),
                    ),
                    Expanded(
                      child: pageView(
                        (data, t) => OnboardingDesktopPage(
                          data: data,
                          animationProgress: t,
                          trailing: data.stepKind == OnboardingStepKind.verified
                              ? const OnboardingAnalyticsToggle()
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space16),
                    _footer(context, isLastPage, accent),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _footer(BuildContext context, bool isLastPage, Color accent) {
    // Sits under the copy column, matching the page layout above it.
    return Row(
      children: [
        const Spacer(),
        const SizedBox(width: AppTokens.space48),
        Expanded(
            child: Row(children: [
          ValueListenableBuilder<double>(
            valueListenable: scrollOffset,
            builder: (context, offset, _) => OnboardingPageIndicators(
              count: pages.length,
              scrollOffset: offset,
              accentColor: accent,
            ),
          ),
          const Spacer(),
          if (isLastPage && onSetupChecklist != null) ...[
            AppButton(
              label: AppLocalizations.of(context)?.onboardingSetupChecklist ??
                  AppCopy.text('ui65f50b6b'),
              variant: AppButtonVariant.ghost,
              foregroundColor: AppTokens.accentFor(context),
              onTap: onSetupChecklist,
            ),
            const SizedBox(width: AppTokens.space12),
          ],
          OnboardingPrimaryButton(
            isLastPage: isLastPage,
            onNext: onNext,
            onFinish: onFinish,
            fullWidth: false,
          ),
        ])),
      ],
    );
  }
}

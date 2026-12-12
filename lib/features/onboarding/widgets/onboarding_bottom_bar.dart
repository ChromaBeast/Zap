import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/features/auth/widgets/auth_button.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/features/onboarding/widgets/onboarding_page_indicators.dart';

/// Phone footer: page dots, the primary CTA and, on the last page, the
/// "Run setup checklist" link.
class OnboardingBottomBar extends StatelessWidget {
  const OnboardingBottomBar({
    super.key,
    required this.pageCount,
    required this.pageIndex,
    required this.scrollOffset,
    required this.accentColor,
    required this.onNext,
    required this.onFinish,
    this.onSetupChecklist,
  });

  final int pageCount;
  final int pageIndex;
  final double scrollOffset;
  final Color accentColor;
  final VoidCallback onNext;
  final VoidCallback onFinish;

  /// Null hides the action (signed-out users cannot open the checklist).
  final VoidCallback? onSetupChecklist;

  @override
  Widget build(BuildContext context) {
    final isLastPage = pageIndex == pageCount - 1;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.space20,
            AppTokens.space4,
            AppTokens.space20,
            AppTokens.space16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: OnboardingPageIndicators(
                  count: pageCount,
                  scrollOffset: scrollOffset,
                  accentColor: accentColor,
                ),
              ),
              const SizedBox(height: AppTokens.space20),
              OnboardingPrimaryButton(
                isLastPage: isLastPage,
                onNext: onNext,
                onFinish: onFinish,
              ),
              if (isLastPage && onSetupChecklist != null) ...[
                const SizedBox(height: AppTokens.space8),
                AppButton(
                  label:
                      AppLocalizations.of(context)?.onboardingSetupChecklist ??
                          AppCopy.text('ui65f50b6b'),
                  variant: AppButtonVariant.ghost,
                  fullWidth: true,
                  foregroundColor: AppTokens.accentFor(context),
                  onTap: onSetupChecklist,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// "Continue" / "Get started" call to action.
class OnboardingPrimaryButton extends StatelessWidget {
  const OnboardingPrimaryButton({
    super.key,
    required this.isLastPage,
    required this.onNext,
    required this.onFinish,
    this.fullWidth = true,
  });

  final bool isLastPage;
  final VoidCallback onNext;
  final VoidCallback onFinish;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = isLastPage
        ? (l10n?.onboardingFinish ?? AppCopy.text('uie83ca5ee'))
        : (l10n?.onboardingContinue ?? AppCopy.text('uiab43d664'));
    final onTap = isLastPage ? onFinish : onNext;
    // AuthButton fills its width; AppButton's fullWidth keeps the pill at its
    // intrinsic width.
    final button = fullWidth
        ? AuthButton(label: label, onTap: onTap)
        : AppButton(label: label, onTap: onTap);
    return button;
  }
}

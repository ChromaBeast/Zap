import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/auth/widgets/auth_brand_mark.dart';
import 'package:zap/l10n/app_localizations.dart';

/// Onboarding top bar: Zap brand mark on the left, "Skip" on the right
/// (hidden on the last page).
class OnboardingBrandPill extends StatelessWidget {
  const OnboardingBrandPill({
    super.key,
    required this.isLastPage,
    this.textColor,
    required this.onSkip,
    this.showBrand = true,
  });

  final bool isLastPage;
  final Color? textColor;
  final VoidCallback onSkip;
  final bool showBrand;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space20),
        child: Row(
          children: [
            if (showBrand) const AuthBrandMark(logoSize: 32),
            const Spacer(),
            OnboardingSkipButton(
              visible: !isLastPage,
              color: textColor,
              onSkip: onSkip,
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact accent "Skip" link.
class OnboardingSkipButton extends StatelessWidget {
  const OnboardingSkipButton({
    super.key,
    required this.visible,
    required this.onSkip,
    this.color,
  });

  final bool visible;
  final VoidCallback onSkip;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AnimatedOpacity(
      opacity: visible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 200),
      child: IgnorePointer(
        ignoring: !visible,
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: onSkip,
            borderRadius: BorderRadius.circular(AppTokens.r12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    l10n?.onboardingSkip ?? AppCopy.text('uic197c7e2'),
                    style: AppTokens.bodyMd.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: color ?? AppTokens.accentFor(context),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

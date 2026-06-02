import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';
import 'package:zap/core/widgets/zap_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await Zap.find<OnboardingService>().markCompleted();
    if (!mounted) return;
    await Zap.offAllNamed(AppRoutes.root);
  }

  Future<void> _nextPage() async {
    await _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textSecondary = AppColors.getTextSecondary(context);

    final pages = [
      (
        icon: LucideIcons.send,
        title: l10n?.onboardingSendTitle ?? 'Send In Seconds',
        description: l10n?.onboardingSendDescription ??
            'Pick files, choose a target, and send in one flow without public links.',
      ),
      (
        icon: LucideIcons.shieldAlert,
        title: l10n?.onboardingPrivacyTitle ?? 'Stay Discoverable on Your Terms',
        description: l10n?.onboardingPrivacyDescription ??
            'People can find you by exact email. Hide discovery or block anyone anytime.',
      ),
      (
        icon: LucideIcons.checkSquare,
        title: l10n?.onboardingTrackTitle ?? 'Track Every Transfer',
        description: l10n?.onboardingTrackDescription ??
            'Use setup checks to enable permissions and keep transfer progress visible.',
      ),
    ];
    final isLastPage = _pageIndex == pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: ZapButton(
                  label: l10n?.onboardingSkip ?? 'Skip',
                  variant: ZapButtonVariant.ghost,
                  compact: true,
                  onTap: _finish,
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: pages.length,
                  onPageChanged: (index) => setState(() => _pageIndex = index),
                  itemBuilder: (_, index) {
                    final item = pages[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Large illustration area
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item.icon,
                            size: 64,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        Text(
                          item.title,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.displayLarge.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          item.description,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: textSecondary,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              // Page Indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  pages.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                    width: index == _pageIndex ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: index == _pageIndex ? AppColors.primary : AppColors.getBorder(context),
                      borderRadius: BorderRadius.circular(AppRadius.radiusFull),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              // Continue / Finish CTA
              ZapButton(
                label: isLastPage
                    ? (l10n?.onboardingFinish ?? 'Finish')
                    : (l10n?.onboardingContinue ?? 'Continue'),
                variant: ZapButtonVariant.primary,
                fullWidth: true,
                onTap: isLastPage ? _finish : _nextPage,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

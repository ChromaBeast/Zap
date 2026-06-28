import 'package:flutter/material.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'onboarding_painter.dart';
import 'onboarding_widgets.dart';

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
      duration: AppMotion.normal,
      curve: AppMotion.ease,
    );
  }

  Future<void> _runSetupChecklist() async {
    await Zap.find<OnboardingService>().markCompleted();
    if (!mounted) return;
    await Zap.toNamed(AppRoutes.setupChecklist);
    if (!mounted) return;
    await Zap.offAllNamed(AppRoutes.root);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = [
      const OnboardingPageData(
        title: 'Discover Devices',
        description: 'Find nearby devices instantly.',
        color: AppTokens.signalBlue,
        accent: AppTokens.signalAmber,
        painter: OnboardingIllustrationKind.radar,
      ),
      const OnboardingPageData(
        title: 'Select Files',
        description: 'Lift files from folders and build a transfer stack.',
        color: AppTokens.signalAmber,
        accent: AppTokens.signalPurple,
        painter: OnboardingIllustrationKind.fileStack,
      ),
      const OnboardingPageData(
        title: 'Transfer',
        description: 'Watch files move from this device to the receiver.',
        color: AppTokens.signalGreen,
        accent: AppTokens.signalBlue,
        painter: OnboardingIllustrationKind.transfer,
      ),
      const OnboardingPageData(
        title: 'Verify',
        description: 'Every transfer verified.',
        color: AppTokens.signalPurple,
        accent: AppTokens.signalGreen,
        painter: OnboardingIllustrationKind.proof,
      ),
    ];
    final isLastPage = _pageIndex == pages.length - 1;

    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            physics: const BouncingScrollPhysics(),
            itemCount: pages.length,
            onPageChanged: (index) => setState(() => _pageIndex = index),
            itemBuilder: (context, index) => CinematicPage(data: pages[index]),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppTokens.bg.withValues(alpha: 0.10),
                      AppTokens.bg.withValues(alpha: 0.94),
                    ],
                    stops: const [0, 0.58, 1],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.space20),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: AnimatedOpacity(
                      opacity: isLastPage ? 0.0 : 1.0,
                      duration: AppMotion.quick,
                      child: IgnorePointer(
                        ignoring: isLastPage,
                        child: AppButton(
                          label: l10n?.onboardingSkip ?? 'Skip',
                          variant: AppButtonVariant.ghost,
                          size: AppButtonSize.sm,
                          onTap: _finish,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  _PageIndicators(count: pages.length, activeIndex: _pageIndex),
                  const SizedBox(height: AppTokens.space20),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: isLastPage
                              ? (l10n?.onboardingFinish ?? 'Get Started')
                              : (l10n?.onboardingContinue ?? 'Continue'),
                          fullWidth: true,
                          onTap: isLastPage ? _finish : _nextPage,
                        ),
                      ),
                    ],
                  ),
                  if (isLastPage) ...[
                    const SizedBox(height: AppTokens.space8),
                    AppButton(
                      label: l10n?.onboardingSetupChecklist ??
                          'Run Setup Checklist',
                      variant: AppButtonVariant.ghost,
                      size: AppButtonSize.sm,
                      fullWidth: true,
                      foregroundColor: AppTokens.signalBlue,
                      onTap: _runSetupChecklist,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PageIndicators extends StatelessWidget {
  final int count;
  final int activeIndex;

  const _PageIndicators({required this.count, required this.activeIndex});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var index = 0; index < count; index++)
          AnimatedContainer(
            duration: AppMotion.normal,
            curve: AppMotion.spring,
            margin: const EdgeInsets.symmetric(horizontal: AppTokens.space4),
            width: index == activeIndex ? 32.0 : 8.0,
            height: 8,
            decoration: BoxDecoration(
              color: Colors.white
                  .withValues(alpha: index == activeIndex ? 1.0 : 0.4),
              borderRadius: BorderRadius.circular(AppTokens.rFull),
            ),
          ),
      ],
    );
  }
}

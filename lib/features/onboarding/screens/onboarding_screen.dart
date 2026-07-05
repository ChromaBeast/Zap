import 'package:flutter/material.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'onboarding_painter.dart';
import 'onboarding_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  double _scrollOffset = 0.0;
  int _pageIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _pageController.removeListener(_onScroll);
    _pageController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_pageController.hasClients) {
      setState(() {
        _scrollOffset = _pageController.page ?? 0.0;
      });
    }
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
        description: 'Every transfer is cryptographically verified.',
        color: AppTokens.signalPurple,
        accent: AppTokens.signalGreen,
        painter: OnboardingIllustrationKind.proof,
      ),
    ];

    final isLastPage = _pageIndex == pages.length - 1;

    // Smoothly interpolate ambient color based on scroll offset
    final clampedOffset = _scrollOffset.clamp(0.0, pages.length - 1.0);
    final currentIdx = clampedOffset.floor();
    final progress = clampedOffset - currentIdx;
    final activeColor = pages[currentIdx].color;
    final nextColor = currentIdx < pages.length - 1
        ? pages[currentIdx + 1].color
        : pages[currentIdx].color;
    final interpolatedColor = Color.lerp(activeColor, nextColor, progress) ?? activeColor;

    return AppScaffold(
      safeArea: false,
      padding: EdgeInsets.zero,
      ambient: AmbientMode.breathe,
      ambientColor: interpolatedColor,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            physics: const BouncingScrollPhysics(),
            itemCount: pages.length,
            onPageChanged: (index) => setState(() => _pageIndex = index),
            itemBuilder: (context, index) {
              final double pageOffset = _scrollOffset - index;
              return CinematicPage(
                data: pages[index],
                pageOffset: pageOffset,
              );
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.space24),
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
                  OnboardingPageIndicators(count: pages.length, scrollOffset: _scrollOffset),
                  const SizedBox(height: AppTokens.space24),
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
                    const SizedBox(height: AppTokens.space12),
                    AppButton(
                      label: l10n?.onboardingSetupChecklist ?? 'Run Setup Checklist',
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

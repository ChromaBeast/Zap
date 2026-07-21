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

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  double _scrollOffset = 0.0;
  int _pageIndex = 0;

  // Button entry animation
  late final AnimationController _btnCtrl;
  late final Animation<double> _btnFade;
  late final Animation<Offset> _btnSlide;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_onScroll);

    _btnCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _btnFade = CurvedAnimation(parent: _btnCtrl, curve: Curves.easeOut);
    _btnSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _btnCtrl, curve: Curves.easeOut));

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _btnCtrl.forward();
    });
  }

  @override
  void dispose() {
    _pageController.removeListener(_onScroll);
    _pageController.dispose();
    _btnCtrl.dispose();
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
      curve: Curves.easeInOutCubic,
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

    // All pages share brand cyan — accent provides per-page identity
    final pages = [
      const OnboardingPageData(
        title: 'Discover\nDevices',
        description:
            'Find nearby devices in an instant. No pairing, no passwords — just tap and go.',
        color: AppTokens.signalBlue,
        accent: AppTokens.signalAmber,
        painter: OnboardingIllustrationKind.radar,
        stepNumber: 1,
      ),
      const OnboardingPageData(
        title: 'Pick\nYour Files',
        description:
            'Lift anything — photos, videos, docs — and stack them for a single seamless send.',
        color: AppTokens.signalBlue,
        accent: AppTokens.signalAmber,
        painter: OnboardingIllustrationKind.fileStack,
        stepNumber: 2,
      ),
      const OnboardingPageData(
        title: 'Instant\nTransfer',
        description:
            'Watch your files fly across the room in real-time. No cloud, no waiting.',
        color: AppTokens.signalBlue,
        accent: AppTokens.signalGreen,
        painter: OnboardingIllustrationKind.transfer,
        stepNumber: 3,
      ),
      const OnboardingPageData(
        title: 'Always\nVerified',
        description:
            'Every transfer is cryptographically verified. Your files arrive exactly as sent.',
        color: AppTokens.signalBlue,
        accent: AppTokens.signalGreen,
        painter: OnboardingIllustrationKind.proof,
        stepNumber: 4,
      ),
    ];

    final isLastPage = _pageIndex == pages.length - 1;

    // Ambient color stays brand cyan — no jarring per-page shifts
    const ambientColor = AppTokens.signalBlue;

    return AppScaffold(
      safeArea: false,
      padding: EdgeInsets.zero,
      ambient: AmbientMode.breathe,
      ambientColor: ambientColor,
      body: Stack(
        children: [
          // Page content
          PageView.builder(
            controller: _pageController,
            physics: const BouncingScrollPhysics(),
            itemCount: pages.length,
            onPageChanged: (index) =>
                setState(() => _pageIndex = index),
            itemBuilder: (context, index) {
              final double pageOffset = _scrollOffset - index;
              return CinematicPage(
                data: pages[index],
                pageOffset: pageOffset,
              );
            },
          ),

          // Bottom controls
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: FadeTransition(
                opacity: _btnFade,
                child: SlideTransition(
                  position: _btnSlide,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTokens.space24,
                      AppTokens.space16,
                      AppTokens.space24,
                      AppTokens.space32,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OnboardingPageIndicators(
                          count: pages.length,
                          scrollOffset: _scrollOffset,
                        ),
                        const SizedBox(height: AppTokens.space24),
                        Row(
                          children: [
                            // Skip — only show until last page
                            AnimatedSize(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOut,
                              child: isLastPage
                                  ? const SizedBox.shrink()
                                  : Padding(
                                      padding: const EdgeInsets.only(
                                          right: AppTokens.space12),
                                      child: AppButton(
                                        label: l10n?.onboardingSkip ??
                                            'Skip',
                                        variant: AppButtonVariant.ghost,
                                        size: AppButtonSize.sm,
                                        onTap: _finish,
                                      ),
                                    ),
                            ),
                            Expanded(
                              child: AppButton(
                                label: isLastPage
                                    ? (l10n?.onboardingFinish ??
                                        'Get Started')
                                    : (l10n?.onboardingContinue ??
                                        'Continue'),
                                fullWidth: true,
                                onTap: isLastPage ? _finish : _nextPage,
                              ),
                            ),
                          ],
                        ),
                        if (isLastPage) ...[
                          const SizedBox(height: AppTokens.space12),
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}

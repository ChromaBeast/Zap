import 'package:flutter/material.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_scaffold.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/onboarding/models/onboarding_page_data.dart';
import 'package:zap/features/onboarding/widgets/onboarding_brand_pill.dart';
import 'package:zap/features/onboarding/widgets/onboarding_page_content.dart';
import 'package:zap/features/onboarding/widgets/onboarding_bottom_bar.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _animController;
  final ValueNotifier<double> _scrollNotifier = ValueNotifier<double>(0.0);

  List<OnboardingPageData> _pages = const [];
  int _pageIndex = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _animController.repeat();
    _pageController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pages = buildOnboardingData(AppLocalizations.of(context));
  }

  @override
  void dispose() {
    _pageController.removeListener(_onScroll);
    _pageController.dispose();
    _animController.dispose();
    _scrollNotifier.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_pageController.hasClients) {
      _scrollNotifier.value = _pageController.page ?? 0.0;
    }
  }

  Future<void> _finish() async {
    if (Zap.isRegistered<OnboardingService>()) {
      await Zap.find<OnboardingService>().markCompleted();
    }
    if (!mounted) return;
    await Zap.offAllNamed(AppRoutes.root);
  }

  Future<void> _nextPage() async {
    final next = (_pageIndex + 1).clamp(0, _pages.length - 1);
    if (AppMotion.isReduced(context)) {
      _pageController.jumpToPage(next);
      return;
    }
    await _pageController.nextPage(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _runSetupChecklist() async {
    if (Zap.isRegistered<OnboardingService>()) {
      await Zap.find<OnboardingService>().markCompleted();
    }
    if (!mounted) return;
    await Zap.toNamed(AppRoutes.setupChecklist);
    if (!mounted) return;
    await Zap.offAllNamed(AppRoutes.root);
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _pageIndex == _pages.length - 1;
    final currentAccent = _pages.isNotEmpty ? _pages[_pageIndex].accent : AppTokens.signalBlue;

    return AppScaffold(
      safeArea: true,
      padding: EdgeInsets.zero,
      ambient: AmbientMode.breathe,
      ambientColor: currentAccent,
      body: Column(
        children: [
          // Top Brand Pill
          OnboardingBrandPill(
            isLastPage: isLastPage,
            onSkip: _finish,
          ),
          // Center Swipable Content
          Expanded(
            child: AnimatedBuilder(
              animation: _animController,
              builder: (context, _) => PageView.builder(
                controller: _pageController,
                physics: const BouncingScrollPhysics(),
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _pageIndex = index),
                itemBuilder: (context, index) => OnboardingPageContent(
                  data: _pages[index],
                  animationProgress: _animController.value,
                ),
              ),
            ),
          ),
          // Bottom CTA & Indicators Bar
          ValueListenableBuilder<double>(
            valueListenable: _scrollNotifier,
            builder: (context, scrollOffset, _) => OnboardingBottomBar(
              pageCount: _pages.length,
              pageIndex: _pageIndex,
              scrollOffset: scrollOffset,
              accentColor: currentAccent,
              onNext: _nextPage,
              onFinish: _finish,
              onSetupChecklist: _runSetupChecklist,
            ),
          ),
        ],
      ),
    );
  }
}

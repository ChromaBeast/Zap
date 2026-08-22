import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'onboarding_indicators.dart';
import 'onboarding_page.dart';
import 'onboarding_painter.dart';
import 'onboarding_pages.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  /// Live scroll position. Handed to the pages and the indicators so a swipe
  /// rebuilds only what moves. The previous `setState` in this listener rebuilt
  /// the whole pager and both buttons on every frame of every swipe.
  final ValueNotifier<double> _scroll = ValueNotifier<double>(0);

  List<OnboardingPageData> _pages = const [];
  int _pageIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pages = buildOnboardingPages(AppLocalizations.of(context));
  }

  @override
  void dispose() {
    _pageController.removeListener(_onScroll);
    _pageController.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_pageController.hasClients) {
      _scroll.value = _pageController.page ?? 0;
    }
  }

  Future<void> _finish() async {
    await Zap.find<OnboardingService>().markCompleted();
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
      duration: AppMotion.normal,
      curve: AppMotion.emphasizedInOut,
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
    return AppScaffold(
      safeArea: false,
      padding: EdgeInsets.zero,
      ambient: AmbientMode.breathe,
      // Held on brand blue for all four pages: a per-page hue shift on a
      // full-screen wash is the one place a colour change is impossible to miss.
      ambientColor: AppTokens.signalBlue,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            physics: const BouncingScrollPhysics(),
            itemCount: _pages.length,
            onPageChanged: (index) => setState(() => _pageIndex = index),
            itemBuilder: (context, index) => CinematicPage(
              data: _pages[index],
              stepLabel: onboardingStepLabel(
                AppLocalizations.of(context),
                step: index + 1,
                total: _pages.length,
              ),
              scroll: _scroll,
              index: index,
              isActive: index == _pageIndex,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: AppEntranceStagger(
                delay: const Duration(milliseconds: 60),
                child: _Controls(
                  pageCount: _pages.length,
                  pageIndex: _pageIndex,
                  scroll: _scroll,
                  onSkip: _finish,
                  onNext: _nextPage,
                  onFinish: _finish,
                  onSetupChecklist: _runSetupChecklist,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Indicators plus the button row.
///
/// Both optional buttons keep their slot on every page and cross-fade instead of
/// being inserted and removed. They used to reflow the row on the last page,
/// which moved the primary call to action out from under the finger that had
/// just tapped Continue.
class _Controls extends StatelessWidget {
  const _Controls({
    required this.pageCount,
    required this.pageIndex,
    required this.scroll,
    required this.onSkip,
    required this.onNext,
    required this.onFinish,
    required this.onSetupChecklist,
  });

  final int pageCount;
  final int pageIndex;
  final ValueListenable<double> scroll;
  final VoidCallback onSkip;
  final VoidCallback onNext;
  final VoidCallback onFinish;
  final VoidCallback onSetupChecklist;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLastPage = pageIndex == pageCount - 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.space24,
        AppTokens.space16,
        AppTokens.space24,
        AppTokens.space32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ValueListenableBuilder<double>(
            valueListenable: scroll,
            builder: (context, offset, _) => OnboardingPageIndicators(
              count: pageCount,
              scrollOffset: offset,
            ),
          ),
          const SizedBox(height: AppTokens.space24),
          Row(
            children: [
              _FadeSlot(
                hidden: isLastPage,
                child: Padding(
                  padding: const EdgeInsets.only(right: AppTokens.space12),
                  child: AppButton(
                    label: l10n?.onboardingSkip ?? 'Skip',
                    variant: AppButtonVariant.ghost,
                    size: AppButtonSize.sm,
                    onTap: onSkip,
                  ),
                ),
              ),
              Expanded(
                child: AppButton(
                  label: isLastPage
                      ? (l10n?.onboardingFinish ?? 'Get started')
                      : (l10n?.onboardingContinue ?? 'Continue'),
                  fullWidth: true,
                  onTap: isLastPage ? onFinish : onNext,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space12),
          _FadeSlot(
            hidden: !isLastPage,
            child: AppButton(
              label: l10n?.onboardingSetupChecklist ?? 'Run setup checklist',
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.sm,
              fullWidth: true,
              foregroundColor: AppTokens.signalBlue,
              onTap: onSetupChecklist,
            ),
          ),
        ],
      ),
    );
  }
}

/// Holds its child's space and fades it out, rather than removing it. Keeps the
/// row geometry fixed and stays off-limits to taps and screen readers while
/// hidden.
class _FadeSlot extends StatelessWidget {
  const _FadeSlot({required this.hidden, required this.child});

  final bool hidden;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: hidden ? 0 : 1,
      duration: AppMotion.fadeFor(context, AppMotion.quick),
      curve: AppMotion.emphasizedOut,
      child: ExcludeSemantics(
        excluding: hidden,
        child: IgnorePointer(ignoring: hidden, child: child),
      ),
    );
  }
}

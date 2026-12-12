import 'package:zap/shared/services/system/analytics/telemetry_consent.dart';
import 'package:zap/features/onboarding/widgets/onboarding_tone.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/onboarding/models/onboarding_page_data.dart';
import 'package:zap/features/onboarding/screens/onboarding_desktop_view.dart';
import 'package:zap/features/onboarding/widgets/onboarding_brand_pill.dart';
import 'package:zap/features/onboarding/widgets/onboarding_page_content.dart';
import 'package:zap/features/onboarding/widgets/onboarding_bottom_bar.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  /// Window width from which onboarding shows as a centred card.
  static const double desktopBreakpoint = 1024;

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
    _pageController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    AppMotion.loopUnlessReduced(context, _animController);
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

  /// Onboarding has its own analytics toggle, so the one-time consent
  /// prompt for earlier users never follows it.
  Future<void> _markCompleted() async {
    await TelemetryConsent.markPrompted();
    if (Zap.isRegistered<OnboardingService>()) {
      await Zap.find<OnboardingService>().markCompleted();
    }
  }

  Future<void> _finish() async {
    await _markCompleted();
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
    await _markCompleted();
    if (!mounted) return;
    await Zap.toNamed(AppRoutes.setupChecklist);
    if (!mounted) return;
    await Zap.offAllNamed(AppRoutes.root);
  }

  /// The checklist is behind sign-in; offering it to signed-out users only
  /// bounced them to the login screen.
  bool get _signedIn =>
      Zap.isRegistered<AuthService>() &&
      Zap.find<AuthService>().currentUser != null;

  VoidCallback? get _setupChecklistAction =>
      _signedIn ? _runSetupChecklist : null;

  Color get _accent => onboardingTone(context,
      _pages.isNotEmpty ? _pages[_pageIndex].accent : AppTokens.signalBlue);

  Widget _pageView(
      Widget Function(OnboardingPageData data, Animation<double> t) page) {
    return PageView.builder(
      controller: _pageController,
      physics: const BouncingScrollPhysics(),
      itemCount: _pages.length,
      onPageChanged: (index) => setState(() => _pageIndex = index),
      itemBuilder: (context, index) => page(_pages[index], _animController),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _pageIndex == _pages.length - 1;
    final desktop =
        MediaQuery.sizeOf(context).width >= OnboardingScreen.desktopBreakpoint;

    if (desktop) {
      return OnboardingDesktopView(
        pages: _pages,
        pageIndex: _pageIndex,
        scrollOffset: _scrollNotifier,
        pageView: _pageView,
        onNext: _nextPage,
        onFinish: _finish,
        onSetupChecklist: _setupChecklistAction,
      );
    }

    return Scaffold(
      backgroundColor: AppTokens.backgroundFor(context),
      body: SafeArea(
        child: Column(
          children: [
            OnboardingBrandPill(isLastPage: isLastPage, onSkip: _finish),
            Expanded(
              child: _pageView(
                (data, t) =>
                    OnboardingPageContent(data: data, animationProgress: t),
              ),
            ),
            ValueListenableBuilder<double>(
              valueListenable: _scrollNotifier,
              builder: (context, scrollOffset, _) => OnboardingBottomBar(
                pageCount: _pages.length,
                pageIndex: _pageIndex,
                scrollOffset: scrollOffset,
                accentColor: _accent,
                onNext: _nextPage,
                onFinish: _finish,
                onSetupChecklist: _setupChecklistAction,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

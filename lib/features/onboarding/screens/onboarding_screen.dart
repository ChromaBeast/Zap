import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = [
      (
        icon: Icons.send_to_mobile_rounded,
        title: l10n?.onboardingSendTitle ?? 'Send In Seconds',
        description: l10n?.onboardingSendDescription ??
            'Pick files, choose a target, and send in one flow without uploading to a public link first.',
      ),
      (
        icon: Icons.privacy_tip_outlined,
        title:
            l10n?.onboardingPrivacyTitle ?? 'Stay Discoverable on Your Terms',
        description: l10n?.onboardingPrivacyDescription ??
            'People can find you by exact email only, and you can hide discovery or block anyone you do not trust.',
      ),
      (
        icon: Icons.notifications_active_outlined,
        title: l10n?.onboardingTrackTitle ?? 'Track Every Transfer',
        description: l10n?.onboardingTrackDescription ??
            'Use setup checks to enable permissions and keep transfer progress visible from start to finish.',
      ),
    ];
    final isLastPage = _pageIndex == pages.length - 1;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AppScreenBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _finish,
                    child: Text(l10n?.onboardingSkip ?? 'Skip'),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: pages.length,
                    onPageChanged: (index) {
                      setState(() {
                        _pageIndex = index;
                      });
                    },
                    itemBuilder: (_, index) {
                      final item = pages[index];
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.primaryColor,
                                  AppTheme.secondaryColor,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primaryColor
                                      .withValues(alpha: 0.24),
                                  blurRadius: 28,
                                  offset: const Offset(0, 16),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child:
                                Icon(item.icon, size: 42, color: Colors.white),
                          ),
                          const SizedBox(height: 32),
                          Text(
                            item.title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.6,
                                ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            item.description,
                            textAlign: TextAlign.center,
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      height: 1.5,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.72),
                                    ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    pages.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: index == _pageIndex ? 28 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: index == _pageIndex
                            ? AppTheme.primaryColor
                            : Theme.of(context).dividerColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: isLastPage ? _finish : _nextPage,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 56),
                    backgroundColor: AppTheme.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    isLastPage
                        ? l10n?.onboardingFinish ?? 'Finish'
                        : l10n?.onboardingContinue ?? 'Continue',
                  ),
                ),
                if (isLastPage) ...[
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: _openSetupChecklist,
                    icon: const Icon(Icons.checklist_rtl_rounded),
                    label: Text(
                      l10n?.onboardingSetupChecklist ?? 'Run Setup Checklist',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _finish() async {
    await Zap.find<OnboardingService>().markCompleted();
    if (!mounted) return;
    await Zap.offAllNamed(AppRoutes.root);
  }

  Future<void> _nextPage() async {
    await _pageController.nextPage(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _openSetupChecklist() async {
    await Zap.find<OnboardingService>().markCompleted();
    if (!mounted) return;
    await Zap.toNamed(AppRoutes.setupChecklist);
  }
}

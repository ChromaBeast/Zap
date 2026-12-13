import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/onboarding/models/onboarding_page_data.dart';
import 'package:zap/features/onboarding/screens/onboarding_screen.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/shared/models/transfer_limits.dart';

Future<void> _pumpOnboarding(WidgetTester tester, {required bool dark}) async {
  tester.view.physicalSize = const Size(400, 860);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.lightTheme,
    darkTheme: AppTheme.darkTheme,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: const OnboardingScreen(),
  ));
  // The previews loop forever, so step time instead of settling.
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.text('Continue'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  test('onboarding has three slides: what Zap does, reach, privacy', () {
    final pages = buildOnboardingData(null);
    expect(pages.map((page) => page.stepKind), [
      OnboardingStepKind.discover,
      OnboardingStepKind.transfer,
      OnboardingStepKind.verified,
    ]);
  });

  test('size claims match the real transfer limits', () async {
    // The copy promises 2 GB over the internet; keep it true.
    expect(friendInternetSendLimitBytes, 2 * 1024 * 1024 * 1024);
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final transfer = buildOnboardingData(l10n)[1];
    expect(transfer.description, contains('2 GB'));
    final chips = transfer.badges.map((badge) => badge.label).toList();
    expect(chips, containsAll(['No limit nearby', 'Up to 2 GB online']));
    expect(chips, isNot(contains('No size limits')));
  });

  for (final dark in [false, true]) {
    testWidgets(
        'onboarding renders all three slides (${dark ? 'dark' : 'light'})',
        (tester) async {
      await _pumpOnboarding(tester, dark: dark);
      expect(find.text('Discover devices'), findsOneWidget);
      await _next(tester);
      expect(find.text('Nearby or over the internet'), findsOneWidget);
      expect(find.text('No limit nearby'), findsOneWidget);
      await _next(tester);
      expect(find.text('Always verified'), findsOneWidget);
      expect(find.text('Get started'), findsOneWidget);
      expect(find.text('Continue'), findsNothing);
      expect(tester.takeException(), isNull);
      // Let one-shot entrance timers run out before the tree goes away.
      await tester.pump(const Duration(seconds: 5));
    });
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:get_storage/get_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/features/app_shell/widgets/telemetry_consent_card.dart';
import 'package:zap/shared/services/system/analytics/telemetry_consent.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../shared/get_storage_test_support.dart';

void main() {
  late List<bool> applied;

  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
    await initTestStorage('telemetry_consent_card');
    await GetStorage().erase();
    applied = [];
    TelemetryConsent.crashlyticsApplier = (v) async => applied.add(v);
    TelemetryConsent.performanceApplier = (_) async {};
  });

  tearDown(() async => Zap.reset());

  Future<void> pump(WidgetTester tester, {bool onboarded = true}) async {
    final onboarding = OnboardingService(storage: GetStorage());
    onboarding.isCompleted.value = onboarded;
    await tester.pumpWidget(ProviderScope(
      overrides: [onboardingServiceProvider.overrideWithValue(onboarding)],
      child: const MaterialApp(
        home: Scaffold(body: TelemetryConsentCard()),
      ),
    ));
    await tester.pump();
  }

  testWidgets('existing user sees it once; Allow opts in and hides it',
      (tester) async {
    await pump(tester);
    expect(find.text('Allow'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(GetStorage().read<bool>(TelemetryConsent.promptedKey), isTrue);

    await tester.tap(find.text('Allow'));
    await tester.pump();
    expect(find.text('Allow'), findsNothing);
    expect(TelemetryConsent.isEnabled(), isTrue);
    expect(applied, [true]);

    await tester.pumpWidget(const SizedBox());
    await pump(tester);
    expect(find.text('Allow'), findsNothing);
  });

  testWidgets('Not now hides it and leaves collection off', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Not now'));
    await tester.pump();
    expect(find.text('Not now'), findsNothing);
    expect(TelemetryConsent.isEnabled(), isFalse);
    expect(applied, isEmpty);
  });

  testWidgets('not shown when already decided or before onboarding',
      (tester) async {
    await GetStorage().write(TelemetryConsent.storageKey, false);
    await pump(tester);
    expect(find.text('Allow'), findsNothing);

    await GetStorage().remove(TelemetryConsent.storageKey);
    await pump(tester, onboarded: false);
    expect(find.text('Allow'), findsNothing);
  });

  testWidgets('not shown after first-run onboarding marked it prompted',
      (tester) async {
    await TelemetryConsent.markPrompted();
    await pump(tester);
    expect(find.text('Allow'), findsNothing);
  });
}

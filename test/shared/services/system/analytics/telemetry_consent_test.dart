import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/shared/services/system/analytics/telemetry_consent.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../get_storage_test_support.dart';

void main() {
  late GetStorage storage;
  late List<bool> crashlytics;
  late List<bool> performance;

  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
    storage = await initTestStorage('telemetry_consent');
    await GetStorage().erase();
    crashlytics = [];
    performance = [];
    TelemetryConsent.crashlyticsApplier = (v) async => crashlytics.add(v);
    TelemetryConsent.performanceApplier = (v) async => performance.add(v);
  });

  tearDown(() async {
    await Zap.reset();
  });

  test('defaults to off when unset', () {
    expect(storage.hasData(TelemetryConsent.storageKey), isFalse);
    expect(TelemetryConsent.isEnabled(), isFalse);
  });

  test('apply with unset consent disables crashlytics and performance',
      () async {
    await TelemetryConsent.apply();
    expect(crashlytics, [false]);
    expect(performance, [false]);
  });

  test('setEnabled persists and applies to every SDK', () async {
    await TelemetryConsent.setEnabled(true);
    expect(TelemetryConsent.isEnabled(), isTrue);
    expect(crashlytics, [true]);
    expect(performance, [true]);

    await TelemetryConsent.setEnabled(false);
    expect(TelemetryConsent.isEnabled(), isFalse);
    expect(crashlytics, [true, false]);
    expect(performance, [true, false]);
  });

  test('erasing storage (sign-out) resets consent to off', () async {
    await TelemetryConsent.setEnabled(true);
    await GetStorage().erase();
    expect(TelemetryConsent.isEnabled(), isFalse);
    await TelemetryConsent.apply();
    expect(crashlytics.last, isFalse);
  });

  test('apply swallows SDK errors', () async {
    TelemetryConsent.crashlyticsApplier = (_) async => throw StateError('x');
    await expectLater(TelemetryConsent.apply(true), completes);
    expect(performance, [true]);
  });
}

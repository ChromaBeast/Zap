import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/shared/services/system/locale/locale_service.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';

import '../../get_storage_test_support.dart';

void main() {
  late GetStorage storage;
  setUp(() async => storage = await initTestStorage('onboarding_locale'));
  tearDown(() => storage.save());

  test('onboarding completion is device-global and survives service recreation',
      () async {
    final service = OnboardingService(storage: storage)..onInit();
    expect(service.shouldShow(), isTrue);
    await service.markCompleted();
    expect(service.shouldShow(), isFalse);
    final recreated = OnboardingService(storage: storage)..onInit();
    expect(recreated.shouldShow(), isFalse);
    expect(storage.read<bool>('onboarding.completed'), isTrue);
    service.onClose();
    recreated.onClose();
  });

  test(
      'legacy account completion migrates display state without requiring same account',
      () async {
    await storage.write('unrelated.preference', true);
    await storage.write('onboarding.completed.old-account', false);
    var service = OnboardingService(storage: storage)..onInit();
    expect(service.shouldShow(), isTrue);
    service.onClose();
    await storage.write('onboarding.completed.old-account', true);
    service = OnboardingService(storage: storage)..onInit();
    expect(service.shouldShow(), isFalse);
    service.onClose();
  });

  test('locale normalizes country variants and restores supported Hindi',
      () async {
    await storage.write('app.locale', 'en_GB');
    var service = LocaleService(storage: storage)..onInit();
    expect(service.locale.value, const Locale('en'));
    service.onClose();
    await storage.write('app.locale', 'hi_IN');
    service = LocaleService(storage: storage)..onInit();
    expect(service.locale.value, const Locale('hi'));
    expect(
      service.supportedLocales.map((locale) => locale.languageCode),
      containsAll([
        'en',
        'hi',
        'ar',
        'es',
        'pt',
        'fr',
        'de',
        'id',
        'bn',
        'zh',
        'ja',
        'ru',
        'tr'
      ]),
    );
    service.onClose();
  });

  test('without a saved choice the device language is used when supported',
      () async {
    var service = LocaleService(
      storage: storage,
      deviceLocales: () => const [Locale('sw'), Locale('ar', 'EG')],
    )..onInit();
    expect(service.locale.value, const Locale('ar'));
    expect(storage.read<String>('app.locale'), isNull);
    service.onClose();
    service = LocaleService(
      storage: storage,
      deviceLocales: () => const [Locale('sw')],
    )..onInit();
    expect(service.locale.value, const Locale('en'));
    service.onClose();
  });

  test('choosing the device language drops the saved choice', () async {
    await storage.write('app.locale', 'fr');
    final service = LocaleService(
      storage: storage,
      deviceLocales: () => const [Locale('de', 'AT')],
    )..onInit();
    expect(service.locale.value, const Locale('fr'));
    expect(service.followsDevice.value, isFalse);

    await service.followDevice();
    expect(service.followsDevice.value, isTrue);
    expect(service.locale.value, const Locale('de'));
    expect(storage.read<String>('app.locale'), isNull);

    await service.setLocale(const Locale('ja'));
    expect(service.followsDevice.value, isFalse);
    service.onClose();
  });

  test(
      'locale writes supported choice and normalizes unsupported choices to English',
      () async {
    final service = LocaleService(
      storage: storage,
      deviceLocales: () => const [Locale('en')],
    )..onInit();
    await service.setLocale(const Locale('en', 'US'));
    expect(storage.read<String>('app.locale'), 'en');
    await service.setLocale(const Locale('sw'));
    expect(storage.read<String>('app.locale'), 'en');
    expect(service.locale.value, const Locale('en'));
    await service.setLocale(const Locale('pt', 'BR'));
    expect(storage.read<String>('app.locale'), 'pt');
    expect(service.locale.value, const Locale('pt'));
    service.onClose();
  });
}

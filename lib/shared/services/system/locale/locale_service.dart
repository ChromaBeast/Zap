import 'dart:ui';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/shared/services/system/desktop/desktop_integration_service.dart';

import 'package:zap/shared/state/zap.dart';
import 'package:get_storage/get_storage.dart';

class LocaleService extends AppResource {
  LocaleService({GetStorage? storage, List<Locale> Function()? deviceLocales})
      : _storage = storage ?? GetStorage(),
        _deviceLocales =
            deviceLocales ?? (() => PlatformDispatcher.instance.locales);

  static const _localeKey = 'app.locale';
  final GetStorage _storage;
  final List<Locale> Function() _deviceLocales;

  /// Every locale with an ARB catalog under lib/l10n.
  final List<Locale> supportedLocales = AppLocalizations.supportedLocales;

  final locale = const Locale('en').signal;

  /// Whether the app language follows the device instead of a saved choice.
  final followsDevice = true.signal;

  @override
  void onInit() {
    super.onInit();
    final saved = _storage.read<String>(_localeKey);
    if (saved != null && saved.trim().isNotEmpty) {
      final parts = saved.split('_');
      final restored =
          parts.length == 2 ? Locale(parts[0], parts[1]) : Locale(parts[0]);
      locale.value = supportedLocales
              .any((value) => value.languageCode == restored.languageCode)
          ? Locale(restored.languageCode)
          : const Locale('en');
      followsDevice.value = false;
    } else {
      // No choice saved yet: follow the device language when supported.
      locale.value = _deviceLocale();
      followsDevice.value = true;
    }
    AppCopy.language = locale.value.languageCode;
  }

  Locale _deviceLocale() {
    final device = _deviceLocales().firstWhere(
      (value) => supportedLocales
          .any((supported) => supported.languageCode == value.languageCode),
      orElse: () => const Locale('en'),
    );
    return Locale(device.languageCode);
  }

  /// Drops the saved language so the app follows the device again.
  Future<void> followDevice() async {
    followsDevice.value = true;
    await _storage.remove(_localeKey);
    await _apply(_deviceLocale());
  }

  Future<void> setLocale(Locale next) async {
    next =
        supportedLocales.any((value) => value.languageCode == next.languageCode)
            ? Locale(next.languageCode)
            : const Locale('en');
    followsDevice.value = false;
    final code = next.countryCode == null
        ? next.languageCode
        : '${next.languageCode}_${next.countryCode}';
    await _storage.write(_localeKey, code);
    await _apply(next);
  }

  Future<void> _apply(Locale next) async {
    locale.value = next;
    AppCopy.language = next.languageCode;
    Zap.updateLocale(next);
    await Zap.maybeFind<DesktopIntegrationService>()?.updateConfiguration();
  }
}

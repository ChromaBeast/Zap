import 'dart:ui';

import 'package:zap/shared/state/zap.dart';
import 'package:get_storage/get_storage.dart';

class LocaleService extends AppResource {
  LocaleService({GetStorage? storage}) : _storage = storage ?? GetStorage();

  static const _localeKey = 'app.locale';
  final GetStorage _storage;

  final supportedLocales = const <Locale>[
    Locale('en'),
  ];

  final locale = const Locale('en').signal;

  @override
  void onInit() {
    super.onInit();
    final saved = _storage.read<String>(_localeKey);
    if (saved != null && saved.trim().isNotEmpty) {
      final parts = saved.split('_');
      final restored =
          parts.length == 2 ? Locale(parts[0], parts[1]) : Locale(parts[0]);
      locale.value =
          restored.languageCode == 'en' ? restored : const Locale('en');
    }
  }

  Future<void> setLocale(Locale next) async {
    if (next.languageCode != 'en') next = const Locale('en');
    locale.value = next;
    final code = next.countryCode == null
        ? next.languageCode
        : '${next.languageCode}_${next.countryCode}';
    await _storage.write(_localeKey, code);
    Zap.updateLocale(next);
  }
}

import 'dart:ui';
import 'app_localizations.dart';
part 'app_copy_catalog.g.dart';

/// Shared ARB-backed copy for widgets, presenters, and background notifications.
/// LocaleService owns the selected language; filenames/protocol values bypass it.
class AppCopy {
  static String language = 'en';
  static String text(String key, [List<String> arguments = const []]) =>
      _appCopy(key, arguments, lookupAppLocalizations(Locale(language)));
  static String translate(String source) {
    final key = _appCopySourceKeys[source];
    return key == null ? source : text(key);
  }
}

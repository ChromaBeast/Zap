import 'dart:ui';
import 'app_localizations.dart';
part 'app_copy_catalog.g.dart';

/// Shared ARB-backed copy for widgets, presenters, and background notifications.
/// LocaleService owns the selected language; filenames/protocol values bypass it.
class AppCopy {
  static String language = 'en';
  static String text(String key, [List<String> arguments = const []]) =>
      _appCopy(key, arguments, lookupAppLocalizations(Locale(language)));
  /// Count-aware copy: [oneKey] when [count] is 1, otherwise [otherKey].
  /// [otherKey] gets the count as `{p0}` followed by [rest]; [oneKey] spells
  /// out "1" itself and gets only [rest], starting at `{p0}`.
  static String count(int count, String oneKey, String otherKey,
          [List<String> rest = const []]) =>
      count == 1
          ? text(oneKey, rest)
          : text(otherKey, ['$count', ...rest]);

  static String translate(String source) {
    final key = _appCopySourceKeys[source];
    return key == null ? source : text(key);
  }
}

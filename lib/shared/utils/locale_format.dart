import 'package:intl/intl.dart';
import 'package:zap/l10n/app_copy.dart';

/// Dates and numbers in the app language, not the device default.
class LocaleFormat {
  LocaleFormat._();

  /// The intl locale for dates in [language] (the app language by default).
  ///
  /// English uses intl's built-in default. Other languages need date symbols
  /// (loaded by the Material localizations delegate); until they are, dates
  /// fall back to English instead of throwing.
  static String? dateLocale([String? language]) {
    final code = language ?? AppCopy.language;
    if (code.isEmpty || code == 'en') return null;
    try {
      return DateFormat.localeExists(code) ? code : null;
    } on Exception {
      return null;
    }
  }

  static String _numberLocale() {
    final code = AppCopy.language;
    if (code.isEmpty) return 'en';
    try {
      return NumberFormat.localeExists(code) ? code : 'en';
    } on Exception {
      return 'en';
    }
  }

  /// [value] with exactly [decimals] digits after the separator.
  static String fixed(num value, int decimals) {
    final pattern = decimals <= 0 ? '0' : '0.${'0' * decimals}';
    return NumberFormat(pattern, _numberLocale()).format(value);
  }

  /// A whole percentage such as "42%", written the local way.
  static String percent(int percent) =>
      NumberFormat.percentPattern(_numberLocale()).format(percent / 100);

  /// "10:42" in the app language.
  static String time(DateTime at) => DateFormat.Hm(dateLocale()).format(at);

  /// "Mar 3" in the app language.
  static String monthDay(DateTime at) =>
      DateFormat.MMMd(dateLocale()).format(at);

  /// When something happened, for lists: "10:42" today, "Yesterday", the
  /// weekday within the last week, "Mar 3" this year, else "Mar 3, 2025".
  static String when(DateTime at, {DateTime? now}) {
    final local = at.toLocal();
    final ref = (now ?? DateTime.now()).toLocal();
    // UTC midnights, so a DST change can't make a day 23 or 25 hours long.
    final today = DateTime.utc(ref.year, ref.month, ref.day);
    final day = DateTime.utc(local.year, local.month, local.day);
    final days = today.difference(day).inDays;
    if (days <= 0) return time(local);
    if (days == 1) return AppCopy.text('ui93ae68c7');
    if (days < 7) return DateFormat.EEEE(dateLocale()).format(local);
    if (local.year == ref.year) return monthDay(local);
    return DateFormat.yMMMd(dateLocale()).format(local);
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/utils/locale_format.dart';

void main() {
  tearDown(() => AppCopy.language = 'en');

  test('numbers follow the app language', () {
    AppCopy.language = 'en';
    expect(FileSizeFormatter.format(1536), '1.5 KB');
    expect(LocaleFormat.percent(42), '42%');

    AppCopy.language = 'de';
    expect(FileSizeFormatter.format(1536), '1,5 KB');
    expect(LocaleFormat.fixed(2.25, 1), anyOf('2,2', '2,3'));
    expect(LocaleFormat.percent(42), contains('42'));
    expect(LocaleFormat.percent(42), isNot('42%'));
  });

  test('dates follow the app language once its symbols are loaded', () async {
    await initializeDateFormatting('fr');
    final at = DateTime(2026, 3, 3, 14, 11);
    AppCopy.language = 'en';
    expect(LocaleFormat.monthDay(at), 'Mar 3');

    AppCopy.language = 'fr';
    expect(LocaleFormat.monthDay(at), '3 mars');
    expect(LocaleFormat.time(at), '14:11');
  });

  test('an unknown language falls back to English', () {
    AppCopy.language = 'xx';
    expect(FileSizeFormatter.format(1536), '1.5 KB');
    expect(LocaleFormat.dateLocale(), isNull);
  });
}

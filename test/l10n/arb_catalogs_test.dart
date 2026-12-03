import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show Bidi;
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/shared/services/system/locale/app_language_names.dart';

final _placeholder = RegExp(r'\{(\w+)\}');

Map<String, dynamic> _readArb(File file) =>
    jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

Set<String> _messageKeys(Map<String, dynamic> arb) =>
    arb.keys.where((key) => !key.startsWith('@')).toSet();

Set<String> _placeholdersIn(String message) =>
    _placeholder.allMatches(message).map((match) => match.group(1)!).toSet();

void main() {
  final arbFiles = Directory('lib/l10n')
      .listSync()
      .whereType<File>()
      .where((file) => file.path.endsWith('.arb'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  final english = _readArb(File('lib/l10n/app_en.arb'));
  final englishKeys = _messageKeys(english);
  String localeOf(File file) =>
      RegExp(r'app_(\w+)\.arb$').firstMatch(file.path)!.group(1)!;

  test('ships more than the original three languages', () {
    expect(arbFiles.length, greaterThan(3));
  });

  for (final file in arbFiles) {
    final locale = localeOf(file);
    group('app_$locale.arb', () {
      final arb = _readArb(file);

      test('declares its own locale', () {
        expect(arb['@@locale'], locale);
      });

      test('has exactly the English keys', () {
        final keys = _messageKeys(arb);
        expect(englishKeys.difference(keys), isEmpty,
            reason: 'missing translations in $locale');
        expect(keys.difference(englishKeys), isEmpty,
            reason: 'keys in $locale that English no longer has');
      });

      test('keeps every placeholder and adds none', () {
        for (final key in englishKeys) {
          final source = english[key];
          final translated = arb[key];
          if (source is! String || translated is! String) continue;
          expect(_placeholdersIn(translated), _placeholdersIn(source),
              reason: '$locale:$key');
        }
      });

      test('has no empty translations', () {
        for (final key in englishKeys) {
          expect((arb[key] as String?)?.trim(), isNotEmpty,
              reason: '$locale:$key');
        }
      });
    });
  }

  test('every catalog is generated, selectable and named', () {
    final arbLocales = arbFiles.map(localeOf).toSet();
    expect(
      AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(),
      arbLocales,
    );
    expect(appLanguageNames.keys.toSet(), arbLocales);
  });

  test('Arabic resolves to a right-to-left layout', () {
    final rtl = AppLocalizations.supportedLocales
        .where((locale) => Bidi.isRtlLanguage(locale.languageCode))
        .map((locale) => locale.languageCode);
    expect(rtl, ['ar']);
  });
}

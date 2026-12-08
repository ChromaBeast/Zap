import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/l10n/app_copy.dart';

void main() {
  final catalog = jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
      as Map<String, dynamic>;
  final keys = catalog.keys.where((key) => !key.startsWith('@')).toList();

  setUp(() => AppCopy.language = 'en');

  test('every ARB message resolves to its text, not its key', () {
    final unresolved = keys.where((key) {
      final placeholders =
          (catalog['@$key'] as Map?)?['placeholders'] as Map? ?? const {};
      final text = AppCopy.text(key, List.filled(placeholders.length, '1'));
      return text == key;
    }).toList();
    expect(unresolved, isEmpty,
        reason: 'Run dart run scripts/generate_app_copy.dart');
  });

  test('every copy key used in lib exists in app_en.arb', () {
    final text = RegExp(r"AppCopy\.text\(\s*'([^']+)'");
    final count = RegExp(r"AppCopy\.count\(\s*[^,]+,\s*'([^']+)',\s*'([^']+)'");
    final unknown = <String>{};
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final source = file.readAsStringSync();
      for (final match in text.allMatches(source)) {
        if (!catalog.containsKey(match[1])) {
          unknown.add('${file.path}: ${match[1]}');
        }
      }
      for (final match in count.allMatches(source)) {
        for (final key in [match[1]!, match[2]!]) {
          if (!catalog.containsKey(key)) unknown.add('${file.path}: $key');
        }
      }
    }
    expect(unknown, isEmpty);
  });

  test('the Show QR subtitle is real copy', () {
    expect(AppCopy.text('qrScanToConnect'), 'Scan to connect');
  });
}

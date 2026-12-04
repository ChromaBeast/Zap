import 'dart:convert';
import 'dart:io';

void main() {
  final catalog = jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
      as Map<String, dynamic>;
  final output = StringBuffer(
      '// GENERATED CODE - DO NOT MODIFY BY HAND\npart of \'app_copy.dart\';\n\n');
  output.writeln(
      'String _appCopy(String key, List<String> arguments, AppLocalizations locale) => switch (key) {');
  // Every message key, not only the `ui` ones: a key left out here would show
  // as its raw name on screen. test/l10n/app_copy_keys_test.dart checks this.
  for (final entry in catalog.entries) {
    if (entry.key.startsWith('@')) continue;
    final metadata = catalog['@${entry.key}'] as Map?;
    final placeholders = metadata?['placeholders'] as Map?;
    final types = placeholders?.values
            .map((value) => (value as Map?)?['type'] as String?)
            .toList() ??
        const <String?>[];
    String argument(int i) => types[i] == 'int'
        ? "int.tryParse(arguments.length > $i ? arguments[$i] : '') ?? 0"
        : "arguments.length > $i ? arguments[$i] : ''";
    final args = placeholders == null
        ? ''
        : '(${List.generate(placeholders.length, argument).join(', ')})';
    output.writeln("  '${entry.key}' => locale.${entry.key}$args,");
  }
  output.writeln('  _ => key,\n};');
  output.writeln('const _appCopySourceKeys = <String, String>{');
  // Several keys can share English text; the first key wins so the const map
  // never repeats a source string (a compile error).
  final seenSources = <String>{};
  for (final entry in catalog.entries) {
    if (!entry.key.startsWith('ui') ||
        entry.value is! String ||
        (entry.value as String).contains('{p') ||
        !seenSources.add(entry.value as String)) continue;
    final source = jsonEncode(entry.value).replaceAll(r'$', r'\$');
    output.writeln("  $source: '${entry.key}',");
  }
  output.writeln('};');
  File('lib/l10n/app_copy_catalog.g.dart').writeAsStringSync(output.toString());
}

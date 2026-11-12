import 'dart:convert';
import 'dart:io';

/// Ratchet for silently swallowed errors.
///
/// Counts empty `catch (...) {}` blocks per handwritten file under `lib/` and
/// fails if any file gains one (or a new file adds one) compared with
/// `scripts/empty_catch_baseline.json`. Handle or log the error instead; if
/// swallowing really is correct (best-effort cleanup), say why in a comment
/// inside the block, which no longer counts as empty. After removing empty
/// catches, lower the baseline with
/// `dart run scripts/check_empty_catches.dart --update`.
const _baselinePath = 'scripts/empty_catch_baseline.json';
final _pattern = RegExp(r'\bcatch\s*\([^)]*\)\s*\{\s*\}');

bool _isGenerated(String path) =>
    path.endsWith('.g.dart') ||
    path.endsWith('.freezed.dart') ||
    path.endsWith('.mocks.dart') ||
    path.startsWith('lib/l10n/');

Future<void> main(List<String> args) async {
  final update = args.contains('--update');
  final current = <String, int>{};

  await for (final entity in Directory('lib').list(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final path = entity.path.replaceAll('\\', '/');
    if (_isGenerated(path)) continue;
    final count = _pattern.allMatches(await entity.readAsString()).length;
    if (count > 0) current[path] = count;
  }

  if (update) {
    final sorted = Map.fromEntries(
        current.entries.toList()..sort((a, b) => a.key.compareTo(b.key)));
    File(_baselinePath).writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(sorted)}\n');
    stdout.writeln('Baseline updated: ${_total(current)} empty catches in '
        '${current.length} files.');
    return;
  }

  final baselineFile = File(_baselinePath);
  if (!baselineFile.existsSync()) {
    stderr.writeln('Missing $_baselinePath; run with --update.');
    exit(1);
  }
  final baseline = (jsonDecode(baselineFile.readAsStringSync()) as Map)
      .map((k, v) => MapEntry(k as String, v as int));

  final regressions = <String>[];
  current.forEach((path, count) {
    final allowed = baseline[path] ?? 0;
    if (count > allowed) {
      regressions.add('$path: $count empty catches (baseline $allowed)');
    }
  });

  if (regressions.isNotEmpty) {
    stderr.writeln('Empty catch blocks must not grow. Handle or log the '
        'error, or explain the swallow in a comment inside the block:');
    regressions.forEach(stderr.writeln);
    exit(1);
  }

  final improved = _total(baseline) - _total(current);
  stdout.writeln('Empty catches OK: ${_total(current)} in '
      '${current.length} files'
      '${improved > 0 ? ' ($improved below baseline; run --update)' : ''}.');
}

int _total(Map<String, int> counts) =>
    counts.values.fold(0, (sum, count) => sum + count);

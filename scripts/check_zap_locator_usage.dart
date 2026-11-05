import 'dart:convert';
import 'dart:io';

/// Ratchet for the legacy `Zap` service locator.
///
/// Counts `Zap.put/lazyPut/find/maybeFind` call sites per file under `lib/`
/// and fails if any file gains call sites (or a new file starts using it)
/// compared with `scripts/zap_locator_baseline.json`. New code should use
/// Riverpod providers in `lib/app/providers/`. After migrating call sites,
/// lower the baseline with `dart run scripts/check_zap_locator_usage.dart --update`.
const _baselinePath = 'scripts/zap_locator_baseline.json';
final _pattern = RegExp(r'\bZap\.(put|lazyPut|find|maybeFind)\s*[<(]');

Future<void> main(List<String> args) async {
  final update = args.contains('--update');
  final current = <String, int>{};

  await for (final entity in Directory('lib').list(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final path = entity.path.replaceAll('\\', '/');
    if (path.startsWith('lib/shared/state/zap')) continue;
    final count = _pattern.allMatches(await entity.readAsString()).length;
    if (count > 0) current[path] = count;
  }

  if (update) {
    final sorted = Map.fromEntries(
        current.entries.toList()..sort((a, b) => a.key.compareTo(b.key)));
    File(_baselinePath).writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(sorted)}\n');
    stdout.writeln('Baseline updated: ${_total(current)} call sites in '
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
      regressions.add('$path: $count call sites (baseline $allowed)');
    }
  });

  if (regressions.isNotEmpty) {
    stderr.writeln('The Zap service locator must not grow. Use Riverpod '
        'providers (lib/app/providers/) for new dependencies:');
    regressions.forEach(stderr.writeln);
    exit(1);
  }

  final improved = _total(baseline) - _total(current);
  stdout.writeln('Zap locator usage OK: ${_total(current)} call sites '
      '(${improved > 0 ? "$improved below baseline; run --update to lock in" : "at baseline"}).');
}

int _total(Map<String, int> m) => m.values.fold(0, (a, b) => a + b);

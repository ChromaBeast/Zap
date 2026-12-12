// WARNING: do not run this generator. docs/feature_compatibility_matrix.md is
// now hand-maintained, and this script would overwrite it and recreate the
// deleted docs/feature_compatibility_matrix.json. Nothing in CI or test/ runs it.
import 'dart:io';

import 'src/feature_matrix/data.dart';
import 'src/feature_matrix/reports.dart';

const _divider = '============================================================';

Future<void> main() async {
  final features = buildFeatureMatrix();

  stdout.writeln(_divider);
  stdout.writeln('Zap Feature Compatibility Matrix');
  stdout.writeln(_divider);
  stdout.writeln('Analyzed ${features.length} features.');
  stdout.writeln();

  await _writeReport(
    label: 'Markdown',
    path: 'docs/feature_compatibility_matrix.md',
    contents: buildMarkdownReport(features),
  );
  await _writeReport(
    label: 'JSON',
    path: 'docs/feature_compatibility_matrix.json',
    contents: buildJsonReport(features),
  );

  printSummary(features);
  stdout.writeln('Reports written to docs/.');
}

Future<void> _writeReport({
  required String label,
  required String path,
  required String contents,
}) async {
  final file = File(path);
  await file.create(recursive: true);
  await file.writeAsString(contents);
  stdout.writeln('$label report: ${file.path}');
}

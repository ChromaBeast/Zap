import 'dart:convert';
import 'dart:io';

const _lineLimit = 300;
const _roots = ['lib', 'scripts', 'test', 'integration_test', 'tool'];
const _generatedFileNames = {
  'firebase_options.dart',
  'generated_plugin_registrant.dart',
};
const _generatedSuffixes = [
  '.g.dart',
  '.freezed.dart',
  '.mocks.dart',
];
const _ignoredDirectories = {
  '.dart_tool',
  '.git',
  '.idea',
  '.symlinks',
  'build',
};

Future<void> main() async {
  final repoRoot = _normalizePath(Directory.current.absolute.path);
  final violations = <LineCountViolation>[];
  var scannedFileCount = 0;

  for (final rootName in _roots) {
    final root = Directory(rootName);
    if (!root.existsSync()) {
      continue;
    }

    await for (final entity in root.list(recursive: true, followLinks: false)) {
      if (entity is! File || !_shouldCheck(entity.path)) {
        continue;
      }

      scannedFileCount++;
      final lineCount = await _countLines(entity);
      if (lineCount > _lineLimit) {
        violations.add(
          LineCountViolation(
            path: _relativePath(repoRoot, entity.absolute.path),
            lineCount: lineCount,
          ),
        );
      }
    }
  }

  violations.sort((left, right) {
    final lineComparison = right.lineCount.compareTo(left.lineCount);
    if (lineComparison != 0) {
      return lineComparison;
    }
    return left.path.compareTo(right.path);
  });

  if (violations.isEmpty) {
    stdout.writeln(
      'Checked $scannedFileCount handwritten Dart files. '
      'All are <= $_lineLimit lines.',
    );
    return;
  }

  stderr.writeln(
    'Found ${violations.length} handwritten Dart files above $_lineLimit lines:',
  );
  for (final violation in violations) {
    stderr.writeln(
      '  ${violation.lineCount.toString().padLeft(3)}  ${violation.path}',
    );
  }
  exitCode = 1;
}

bool _shouldCheck(String path) {
  final normalized = _normalizePath(path);
  if (!normalized.endsWith('.dart')) {
    return false;
  }

  final segments = normalized.split('/');
  if (segments.any(_ignoredDirectories.contains)) {
    return false;
  }

  final fileName = segments.last;
  if (_generatedFileNames.contains(fileName)) {
    return false;
  }
  if (fileName == 'app_localizations.dart' ||
      (fileName.startsWith('app_localizations_') &&
          fileName.endsWith('.dart'))) {
    return false;
  }

  return !_generatedSuffixes.any(fileName.endsWith);
}

Future<int> _countLines(File file) async {
  final contents = await file.readAsString();
  if (contents.isEmpty) {
    return 0;
  }
  return const LineSplitter().convert(contents).length;
}

String _relativePath(String repoRoot, String filePath) {
  final normalizedFilePath = _normalizePath(filePath);
  final prefix = '$repoRoot/';
  if (normalizedFilePath.startsWith(prefix)) {
    return normalizedFilePath.substring(prefix.length);
  }
  return normalizedFilePath;
}

String _normalizePath(String path) {
  return path.replaceAll('\\', '/').replaceAll(RegExp(r'/+$'), '');
}

class LineCountViolation {
  const LineCountViolation({required this.path, required this.lineCount});

  final String path;
  final int lineCount;
}

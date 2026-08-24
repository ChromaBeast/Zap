import 'dart:io';

void main() async {
  final lcovFile = File('coverage/lcov.info');
  if (!lcovFile.existsSync()) {
    stderr.writeln('Error: coverage/lcov.info not found. Please run tests with --coverage.');
    exit(1);
  }

  final lines = await lcovFile.readAsLines();
  int totalFound = 0;
  int totalHit = 0;

  // Generated code (*.g.dart / *.freezed.dart) is not hand-testable and is
  // excluded from the analyzer elsewhere too.
  final excluded = RegExp(r'\.(g|freezed)\.dart$');

  String? currentFile;
  int fileFound = 0;
  int fileHit = 0;

  void flush() {
    if (currentFile == null) return;
    if (excluded.hasMatch(currentFile!)) {
      currentFile = null;
      return;
    }
    totalFound += fileFound;
    totalHit += fileHit;
    currentFile = null;
  }

  for (final line in lines) {
    if (line.startsWith('SF:')) {
      flush();
      currentFile = line.substring(3).trim();
      fileFound = 0;
      fileHit = 0;
    } else if (line.startsWith('LF:')) {
      fileFound += int.tryParse(line.substring(3).trim()) ?? 0;
    } else if (line.startsWith('LH:')) {
      fileHit += int.tryParse(line.substring(3).trim()) ?? 0;
    } else if (line.startsWith('end_of_record')) {
      flush();
    }
  }
  flush();

  if (totalFound == 0) {
    stdout.writeln('No lines found for coverage calculations.');
    exit(0);
  }

  final coveragePercent = (totalHit / totalFound) * 100;
  stdout.writeln('Total lines found: $totalFound');
  stdout.writeln('Total lines hit: $totalHit');
  stdout.writeln('Computed code coverage: ${coveragePercent.toStringAsFixed(2)}%');

  const minCoverage = 60.0;
  if (coveragePercent < minCoverage) {
    stderr.writeln('Error: Code coverage (${coveragePercent.toStringAsFixed(2)}%) is below the minimum threshold of $minCoverage%.');
    exit(1);
  }

  stdout.writeln('Success: Code coverage is above the threshold!');
  exit(0);
}

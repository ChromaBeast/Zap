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

  for (final line in lines) {
    if (line.startsWith('LF:')) {
      final val = int.tryParse(line.substring(3).trim());
      if (val != null) totalFound += val;
    } else if (line.startsWith('LH:')) {
      final val = int.tryParse(line.substring(3).trim());
      if (val != null) totalHit += val;
    }
  }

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

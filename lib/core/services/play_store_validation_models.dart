
/// Represents the result of a single validation check
class ValidationResult {
  final String checkName;
  final bool passed;
  final String message;
  final List<String> recommendations;

  ValidationResult({
    required this.checkName,
    required this.passed,
    required this.message,
    required this.recommendations,
  });

  @override
  String toString() {
    final status = passed ? '✅ PASS' : '❌ FAIL';
    final buffer = StringBuffer();
    buffer.writeln('$status - $checkName');
    buffer.writeln('  Message: $message');
    if (recommendations.isNotEmpty) {
      buffer.writeln('  Recommendations:');
      for (final rec in recommendations) {
        buffer.writeln('    - $rec');
      }
    }
    return buffer.toString();
  }
}

/// Represents a complete validation report
class ValidationReport {
  final List<ValidationResult> results;

  ValidationReport({required this.results});

  /// Returns true if all validation checks passed
  bool get allPassed => results.every((r) => r.passed);

  /// Returns the number of passed checks
  int get passedCount => results.where((r) => r.passed).length;

  /// Returns the number of failed checks
  int get failedCount => results.where((r) => !r.passed).length;

  /// Generates a formatted report string
  String generateReport() {
    final buffer = StringBuffer();

    buffer.writeln('═══════════════════════════════════════════════════════');
    buffer.writeln('           Play Store Validation Report');
    buffer.writeln('═══════════════════════════════════════════════════════');
    buffer.writeln();
    buffer.writeln('Summary: $passedCount passed, $failedCount failed');
    buffer.writeln('Overall Status: ${allPassed ? "✅ READY" : "❌ NOT READY"}');
    buffer.writeln();
    buffer.writeln('───────────────────────────────────────────────────────');
    buffer.writeln('Detailed Results:');
    buffer.writeln('───────────────────────────────────────────────────────');
    buffer.writeln();

    for (final result in results) {
      buffer.writeln(result.toString());
      buffer.writeln();
    }

    buffer.writeln('═══════════════════════════════════════════════════════');

    return buffer.toString();
  }
}

// ignore_for_file: avoid_print
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/services/play_store_validator.dart';

/// Test that runs the Play Store validator and generates a report
void main() {
  test('Run Play Store validator and generate report', () async {
    final validator = PlayStoreValidator();

    print('');
    print('Running Play Store validation...');
    print('');

    final report = await validator.validateAll();

    // Print the report
    print(report.generateReport());

    // Save report to file
    final reportFile = File('docs/play_store_validation_report.txt');
    await reportFile.create(recursive: true);
    await reportFile.writeAsString(report.generateReport());
    print('Report saved to: ${reportFile.path}');
    print('');

    // Verify file was created
    expect(await reportFile.exists(), isTrue);

    // Print individual results for debugging
    if (!report.allPassed) {
      print('Failed checks:');
      for (final result in report.results.where((r) => !r.passed)) {
        print('  - ${result.checkName}: ${result.message}');
      }
    }
  });
}

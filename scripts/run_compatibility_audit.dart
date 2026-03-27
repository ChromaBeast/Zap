// ignore_for_file: avoid_print
import 'dart:io';
import 'package:unishare_app/features/transfers/shared/services/compatibility/compatibility_auditor.dart';

/// Script to run the compatibility auditor and generate feature matrix reports
Future<void> main() async {
  print(
      'â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•');
  print('   UniShare Cross-Platform Compatibility Audit');
  print(
      'â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•');
  print('');

  final auditor = CompatibilityAuditor();

  print('Running comprehensive compatibility audit...');
  print('');

  final matrix = await auditor.auditAllFeatures();

  print('Audit complete! Analyzed ${matrix.features.length} features.');
  print('');

  // Generate Markdown report
  print('Generating Markdown report...');
  final markdownReport = matrix.generateMarkdownReport();
  final markdownFile = File('docs/feature_compatibility_matrix.md');
  await markdownFile.create(recursive: true);
  await markdownFile.writeAsString(markdownReport);
  print('âœ… Markdown report saved to: ${markdownFile.path}');
  print('');

  // Generate JSON report
  print('Generating JSON report...');
  final jsonReport = matrix.generateJSONReport();
  final jsonFile = File('docs/feature_compatibility_matrix.json');
  await jsonFile.create(recursive: true);
  await jsonFile.writeAsString(jsonReport);
  print('âœ… JSON report saved to: ${jsonFile.path}');
  print('');

  // Print summary to console
  print(
      'â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•');
  print('                    Summary');
  print(
      'â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•');
  print('');

  // Count features by status for each platform
  var androidSupported = 0;
  var androidPlatformSpecific = 0;
  var androidUnsupported = 0;

  var iosSupported = 0;
  var iosPlatformSpecific = 0;
  var iosUnsupported = 0;

  var windowsSupported = 0;
  var windowsPlatformSpecific = 0;
  var windowsUnsupported = 0;

  for (final feature in matrix.features.values) {
    // Android
    switch (feature.androidStatus) {
      case PlatformStatus.supported:
        androidSupported++;
        break;
      case PlatformStatus.platformSpecific:
        androidPlatformSpecific++;
        break;
      case PlatformStatus.unsupported:
        androidUnsupported++;
        break;
      case PlatformStatus.untested:
        break;
    }

    // iOS
    switch (feature.iosStatus) {
      case PlatformStatus.supported:
        iosSupported++;
        break;
      case PlatformStatus.platformSpecific:
        iosPlatformSpecific++;
        break;
      case PlatformStatus.unsupported:
        iosUnsupported++;
        break;
      case PlatformStatus.untested:
        break;
    }

    // Windows
    switch (feature.windowsStatus) {
      case PlatformStatus.supported:
        windowsSupported++;
        break;
      case PlatformStatus.platformSpecific:
        windowsPlatformSpecific++;
        break;
      case PlatformStatus.unsupported:
        windowsUnsupported++;
        break;
      case PlatformStatus.untested:
        break;
    }
  }

  print('Android:');
  print('  âœ… Supported: $androidSupported');
  print('  âš ï¸  Platform-Specific: $androidPlatformSpecific');
  print('  âŒ Unsupported: $androidUnsupported');
  print('');

  print('iOS:');
  print('  âœ… Supported: $iosSupported');
  print('  âš ï¸  Platform-Specific: $iosPlatformSpecific');
  print('  âŒ Unsupported: $iosUnsupported');
  print('');

  print('Windows:');
  print('  âœ… Supported: $windowsSupported');
  print('  âš ï¸  Platform-Specific: $windowsPlatformSpecific');
  print('  âŒ Unsupported: $windowsUnsupported');
  print('');

  print(
      'â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•');
  print('');
  print('Audit complete! Check the docs/ directory for detailed reports.');
}

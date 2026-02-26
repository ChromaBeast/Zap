// ignore_for_file: avoid_print
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/services/compatibility_auditor.dart';

/// Test that runs the compatibility auditor and generates reports
void main() {
  test('Run compatibility audit and generate reports', () async {
    print('═══════════════════════════════════════════════════════');
    print('   UniShare Cross-Platform Compatibility Audit');
    print('═══════════════════════════════════════════════════════');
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
    print('✅ Markdown report saved to: ${markdownFile.path}');
    print('');

    // Generate JSON report
    print('Generating JSON report...');
    final jsonReport = matrix.generateJSONReport();
    final jsonFile = File('docs/feature_compatibility_matrix.json');
    await jsonFile.create(recursive: true);
    await jsonFile.writeAsString(jsonReport);
    print('✅ JSON report saved to: ${jsonFile.path}');
    print('');

    // Print summary to console
    print('═══════════════════════════════════════════════════════');
    print('                    Summary');
    print('═══════════════════════════════════════════════════════');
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
    print('  ✅ Supported: $androidSupported');
    print('  ⚠️  Platform-Specific: $androidPlatformSpecific');
    print('  ❌ Unsupported: $androidUnsupported');
    print('');

    print('iOS:');
    print('  ✅ Supported: $iosSupported');
    print('  ⚠️  Platform-Specific: $iosPlatformSpecific');
    print('  ❌ Unsupported: $iosUnsupported');
    print('');

    print('Windows:');
    print('  ✅ Supported: $windowsSupported');
    print('  ⚠️  Platform-Specific: $windowsPlatformSpecific');
    print('  ❌ Unsupported: $windowsUnsupported');
    print('');

    print('═══════════════════════════════════════════════════════');
    print('');
    print('Audit complete! Check the docs/ directory for detailed reports.');

    // Verify files were created
    expect(await markdownFile.exists(), isTrue);
    expect(await jsonFile.exists(), isTrue);
  });
}

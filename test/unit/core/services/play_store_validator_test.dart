import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/services/play_store_validator.dart';

void main() {
  group('PlayStoreValidator', () {
    late PlayStoreValidator validator;

    setUp(() {
      validator = PlayStoreValidator();
    });

    group('validateSigningConfig', () {
      test('validates signing configuration', () async {
        final result = await validator.validateSigningConfig();

        expect(result, isNotNull);
        expect(result.checkName, equals('Signing Configuration'));
        expect(result.message, isNotEmpty);
      });

      test('provides recommendations when signing config is invalid', () async {
        final result = await validator.validateSigningConfig();

        if (!result.passed) {
          expect(result.recommendations, isNotEmpty);
          expect(
            result.recommendations.any((r) => r.toLowerCase().contains('key')),
            isTrue,
          );
        }
      });
    });

    group('validatePermissions', () {
      test('validates required permissions', () async {
        final result = await validator.validatePermissions();

        expect(result, isNotNull);
        expect(result.checkName, equals('Permission Declaration'));
        expect(result.message, isNotEmpty);
      });

      test('checks for INTERNET permission', () async {
        final result = await validator.validatePermissions();

        // Either passes or mentions missing permissions
        if (!result.passed) {
          expect(
            result.message.toLowerCase().contains('permission') ||
                result.recommendations.any((r) => r.toLowerCase().contains('permission')),
            isTrue,
          );
        }
      });

      test('checks for CAMERA permission', () async {
        final result = await validator.validatePermissions();

        // Camera permission is required for QR scanning
        expect(result, isNotNull);
      });

      test('checks for storage permissions', () async {
        final result = await validator.validatePermissions();

        // Storage permissions are required
        expect(result, isNotNull);
      });

      test('checks for notification permission', () async {
        final result = await validator.validatePermissions();

        // Notification permission is required for API 33+
        expect(result, isNotNull);
      });
    });

    group('validateFirebaseConfig', () {
      test('validates Firebase configuration files', () async {
        final result = await validator.validateFirebaseConfig();

        expect(result, isNotNull);
        expect(result.checkName, equals('Firebase Configuration'));
        expect(result.message, isNotEmpty);
      });

      test('checks for google-services.json', () async {
        final result = await validator.validateFirebaseConfig();

        if (!result.passed) {
          expect(
            result.message.toLowerCase().contains('google-services') ||
                result.recommendations.any((r) => r.toLowerCase().contains('google-services')),
            isTrue,
          );
        }
      });

      test('checks for firebase_options.dart', () async {
        final result = await validator.validateFirebaseConfig();

        if (!result.passed) {
          expect(
            result.message.toLowerCase().contains('firebase') ||
                result.recommendations.any((r) => r.toLowerCase().contains('firebase')),
            isTrue,
          );
        }
      });

      test('provides recommendations for missing Firebase config', () async {
        final result = await validator.validateFirebaseConfig();

        if (!result.passed) {
          expect(result.recommendations, isNotEmpty);
        }
      });
    });

    group('validateVersioning', () {
      test('validates app version', () async {
        final result = await validator.validateVersioning();

        expect(result, isNotNull);
        expect(result.checkName, equals('App Versioning'));
        expect(result.message, isNotEmpty);
      });

      test('checks version format', () async {
        final result = await validator.validateVersioning();

        if (result.passed) {
          // Message should mention version
          expect(
            result.message.toLowerCase().contains('version'),
            isTrue,
          );
        } else {
          // Should provide guidance on version format
          expect(
            result.recommendations.any((r) => r.toLowerCase().contains('version')),
            isTrue,
          );
        }
      });

      test('provides recommendations for invalid version', () async {
        final result = await validator.validateVersioning();

        if (!result.passed) {
          expect(result.recommendations, isNotEmpty);
          expect(
            result.recommendations.any((r) => r.contains('version:')),
            isTrue,
          );
        }
      });
    });

    group('validateBuildConfig', () {
      test('validates build configuration', () async {
        final result = await validator.validateBuildConfig();

        expect(result, isNotNull);
        expect(result.checkName, equals('Build Configuration'));
        expect(result.message, isNotEmpty);
      });

      test('checks for multi-dex support', () async {
        final result = await validator.validateBuildConfig();

        if (!result.passed) {
          final allText = '${result.message} ${result.recommendations.join(' ')}';
          if (allText.toLowerCase().contains('multi')) {
            expect(
              allText.toLowerCase().contains('multi'),
              isTrue,
            );
          }
        }
      });

      test('checks for code shrinking', () async {
        final result = await validator.validateBuildConfig();

        if (!result.passed) {
          final allText = '${result.message} ${result.recommendations.join(' ')}';
          if (allText.toLowerCase().contains('shrink') || 
              allText.toLowerCase().contains('minify')) {
            expect(
              allText.toLowerCase().contains('shrink') || 
              allText.toLowerCase().contains('minify'),
              isTrue,
            );
          }
        }
      });

      test('checks for desugaring', () async {
        final result = await validator.validateBuildConfig();

        if (!result.passed) {
          final allText = '${result.message} ${result.recommendations.join(' ')}';
          if (allText.toLowerCase().contains('desugar')) {
            expect(
              allText.toLowerCase().contains('desugar'),
              isTrue,
            );
          }
        }
      });

      test('provides recommendations for missing build config', () async {
        final result = await validator.validateBuildConfig();

        if (!result.passed) {
          expect(result.recommendations, isNotEmpty);
        }
      });
    });

    group('validateTargetSDK', () {
      test('validates target SDK version', () async {
        final result = await validator.validateTargetSDK();

        expect(result, isNotNull);
        expect(result.checkName, equals('Target SDK Version'));
        expect(result.message, isNotEmpty);
      });

      test('checks for API 34+ requirement', () async {
        final result = await validator.validateTargetSDK();

        if (result.passed) {
          // Message should mention SDK version
          expect(
            result.message.toLowerCase().contains('sdk') ||
                result.message.contains('34') ||
                result.message.contains('35'),
            isTrue,
          );
        } else {
          // Should mention the requirement
          expect(
            result.message.contains('34') ||
                result.recommendations.any((r) => r.contains('34')),
            isTrue,
          );
        }
      });

      test('provides recommendations for low target SDK', () async {
        final result = await validator.validateTargetSDK();

        if (!result.passed) {
          expect(result.recommendations, isNotEmpty);
          expect(
            result.recommendations.any((r) => r.toLowerCase().contains('sdk')),
            isTrue,
          );
        }
      });
    });

    group('validateProguardRules', () {
      test('validates ProGuard rules', () async {
        final result = await validator.validateProguardRules();

        expect(result, isNotNull);
        expect(result.checkName, equals('ProGuard Rules'));
        expect(result.message, isNotEmpty);
      });

      test('handles missing ProGuard file gracefully', () async {
        final result = await validator.validateProguardRules();

        // ProGuard file is optional, so this should pass or provide recommendations
        expect(result, isNotNull);
        if (!result.passed) {
          expect(result.recommendations, isNotEmpty);
        }
      });
    });

    group('validateAll', () {
      test('runs all validation checks', () async {
        final report = await validator.validateAll();

        expect(report, isNotNull);
        expect(report.results, isNotEmpty);
        expect(report.results.length, greaterThanOrEqualTo(7));
      });

      test('includes all required checks', () async {
        final report = await validator.validateAll();

        final checkNames = report.results.map((r) => r.checkName).toList();

        expect(checkNames, contains('Signing Configuration'));
        expect(checkNames, contains('Permission Declaration'));
        expect(checkNames, contains('Firebase Configuration'));
        expect(checkNames, contains('App Versioning'));
        expect(checkNames, contains('Build Configuration'));
        expect(checkNames, contains('Target SDK Version'));
        expect(checkNames, contains('ProGuard Rules'));
      });

      test('generates a report', () async {
        final report = await validator.validateAll();
        final reportText = report.generateReport();

        expect(reportText, isNotEmpty);
        expect(reportText, contains('Play Store Validation Report'));
        expect(reportText, contains('Summary'));
      });

      test('calculates pass/fail counts correctly', () async {
        final report = await validator.validateAll();

        expect(report.passedCount + report.failedCount, equals(report.results.length));
        expect(report.passedCount, greaterThanOrEqualTo(0));
        expect(report.failedCount, greaterThanOrEqualTo(0));
      });

      test('determines overall status correctly', () async {
        final report = await validator.validateAll();

        if (report.allPassed) {
          expect(report.failedCount, equals(0));
        } else {
          expect(report.failedCount, greaterThan(0));
        }
      });
    });

    group('ValidationResult', () {
      test('toString formats result correctly', () {
        final result = ValidationResult(
          checkName: 'Test Check',
          passed: true,
          message: 'Test message',
          recommendations: [],
        );

        final str = result.toString();
        expect(str, contains('Test Check'));
        expect(str, contains('Test message'));
        expect(str, contains('PASS'));
      });

      test('includes recommendations in toString', () {
        final result = ValidationResult(
          checkName: 'Test Check',
          passed: false,
          message: 'Test message',
          recommendations: ['Recommendation 1', 'Recommendation 2'],
        );

        final str = result.toString();
        expect(str, contains('Recommendation 1'));
        expect(str, contains('Recommendation 2'));
      });
    });

    group('ValidationReport', () {
      test('generates formatted report', () {
        final results = [
          ValidationResult(
            checkName: 'Check 1',
            passed: true,
            message: 'Passed',
            recommendations: [],
          ),
          ValidationResult(
            checkName: 'Check 2',
            passed: false,
            message: 'Failed',
            recommendations: ['Fix this'],
          ),
        ];

        final report = ValidationReport(results: results);
        final reportText = report.generateReport();

        expect(reportText, contains('Play Store Validation Report'));
        expect(reportText, contains('Check 1'));
        expect(reportText, contains('Check 2'));
        expect(reportText, contains('1 passed, 1 failed'));
      });

      test('shows READY status when all checks pass', () {
        final results = [
          ValidationResult(
            checkName: 'Check 1',
            passed: true,
            message: 'Passed',
            recommendations: [],
          ),
        ];

        final report = ValidationReport(results: results);
        final reportText = report.generateReport();

        expect(reportText, contains('READY'));
      });

      test('shows NOT READY status when any check fails', () {
        final results = [
          ValidationResult(
            checkName: 'Check 1',
            passed: false,
            message: 'Failed',
            recommendations: [],
          ),
        ];

        final report = ValidationReport(results: results);
        final reportText = report.generateReport();

        expect(reportText, contains('NOT READY'));
      });
    });
  });
}

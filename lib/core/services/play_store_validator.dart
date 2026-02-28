import 'dart:io';
import 'package:get/get.dart';

/// Validates all Play Store release requirements for Android.
///
/// This service performs comprehensive validation checks to ensure the
/// application meets all technical requirements for Play Store publication.
class PlayStoreValidator extends GetxService {
  /// Validates all Play Store requirements and generates a report
  Future<ValidationReport> validateAll() async {
    Get.log('PlayStoreValidator: Starting comprehensive validation');

    final results = <ValidationResult>[];

    // Run all validation checks
    results.add(await validateSigningConfig());
    results.add(await validatePermissions());
    results.add(await validateFirebaseConfig());
    results.add(await validateVersioning());
    results.add(await validateBuildConfig());
    results.add(await validateTargetSDK());
    results.add(await validateProguardRules());

    Get.log(
        'PlayStoreValidator: Validation complete - ${results.length} checks performed');

    return ValidationReport(results: results);
  }

  /// Validates app signing configuration
  Future<ValidationResult> validateSigningConfig() async {
    Get.log('PlayStoreValidator: Validating signing configuration');

    try {
      // Check if key.properties file exists
      final keyPropertiesFile = File('android/key.properties');
      if (!await keyPropertiesFile.exists()) {
        return ValidationResult(
          checkName: 'Signing Configuration',
          passed: false,
          message: 'key.properties file not found',
          recommendations: [
            'Create android/key.properties file with keystore configuration',
            'Include: storePassword, keyPassword, keyAlias, storeFile',
          ],
        );
      }

      // Read and validate key.properties content
      final content = await keyPropertiesFile.readAsString();
      final requiredKeys = [
        'storePassword',
        'keyPassword',
        'keyAlias',
        'storeFile'
      ];
      final missingKeys = <String>[];

      for (final key in requiredKeys) {
        if (!content.contains('$key=')) {
          missingKeys.add(key);
        }
      }

      if (missingKeys.isNotEmpty) {
        return ValidationResult(
          checkName: 'Signing Configuration',
          passed: false,
          message:
              'key.properties is missing required keys: ${missingKeys.join(", ")}',
          recommendations: [
            'Add missing keys to key.properties file',
            'Ensure all signing configuration is complete',
          ],
        );
      }

      // Check if keystore file exists
      final storeFileMatch = RegExp(r'storeFile=(.+)').firstMatch(content);
      if (storeFileMatch != null) {
        final storeFilePath = storeFileMatch.group(1)?.trim();
        if (storeFilePath != null && storeFilePath.isNotEmpty) {
          final keystoreFile = File('android/$storeFilePath');
          if (!await keystoreFile.exists()) {
            return ValidationResult(
              checkName: 'Signing Configuration',
              passed: false,
              message: 'Keystore file not found: $storeFilePath',
              recommendations: [
                'Generate a keystore file using keytool',
                'Place the keystore file in the android/ directory',
                'Update storeFile path in key.properties',
              ],
            );
          }
        }
      }

      return ValidationResult(
        checkName: 'Signing Configuration',
        passed: true,
        message: 'Signing configuration is properly set up',
        recommendations: [],
      );
    } catch (e) {
      return ValidationResult(
        checkName: 'Signing Configuration',
        passed: false,
        message: 'Error validating signing configuration: $e',
        recommendations: [
          'Check file permissions and paths',
          'Ensure key.properties is properly formatted',
        ],
      );
    }
  }

  /// Validates required permissions in AndroidManifest.xml
  Future<ValidationResult> validatePermissions() async {
    Get.log('PlayStoreValidator: Validating permissions');

    try {
      final manifestFile = File('android/app/src/main/AndroidManifest.xml');
      if (!await manifestFile.exists()) {
        return ValidationResult(
          checkName: 'Permission Declaration',
          passed: false,
          message: 'AndroidManifest.xml not found',
          recommendations: [
            'Ensure AndroidManifest.xml exists in android/app/src/main/',
          ],
        );
      }

      final content = await manifestFile.readAsString();

      // Required permissions for UniShare
      final requiredPermissions = {
        'android.permission.INTERNET': 'Required for network communication',
        'android.permission.CAMERA': 'Required for QR code scanning',
        'android.permission.READ_MEDIA_IMAGES':
            'Required for file access (API 33+)',
        'android.permission.READ_MEDIA_VIDEO':
            'Required for file access (API 33+)',
        'android.permission.READ_MEDIA_AUDIO':
            'Required for file access (API 33+)',
        'android.permission.READ_EXTERNAL_STORAGE':
            'Required for file access (API < 33)',
        'android.permission.POST_NOTIFICATIONS':
            'Required for notifications (API 33+)',
        'android.permission.FOREGROUND_SERVICE':
            'Required for background file transfers',
      };

      final missingPermissions = <String, String>{};

      for (final entry in requiredPermissions.entries) {
        final permission = entry.key;
        final reason = entry.value;

        if (!content.contains(permission)) {
          missingPermissions[permission] = reason;
        }
      }

      if (missingPermissions.isNotEmpty) {
        final recommendations = missingPermissions.entries
            .map((e) => 'Add ${e.key}: ${e.value}')
            .toList();

        return ValidationResult(
          checkName: 'Permission Declaration',
          passed: false,
          message:
              'Missing ${missingPermissions.length} required permission(s)',
          recommendations: recommendations,
        );
      }

      return ValidationResult(
        checkName: 'Permission Declaration',
        passed: true,
        message: 'All required permissions are declared',
        recommendations: [],
      );
    } catch (e) {
      return ValidationResult(
        checkName: 'Permission Declaration',
        passed: false,
        message: 'Error validating permissions: $e',
        recommendations: [
          'Check AndroidManifest.xml file format',
          'Ensure file is readable',
        ],
      );
    }
  }

  /// Validates Firebase configuration files
  Future<ValidationResult> validateFirebaseConfig() async {
    Get.log('PlayStoreValidator: Validating Firebase configuration');

    try {
      // Check google-services.json
      final googleServicesFile = File('android/app/google-services.json');
      if (!await googleServicesFile.exists()) {
        return ValidationResult(
          checkName: 'Firebase Configuration',
          passed: false,
          message: 'google-services.json not found',
          recommendations: [
            'Download google-services.json from Firebase Console',
            'Place it in android/app/ directory',
          ],
        );
      }

      // Check firebase_options.dart
      final firebaseOptionsFile = File('lib/firebase_options.dart');
      if (!await firebaseOptionsFile.exists()) {
        return ValidationResult(
          checkName: 'Firebase Configuration',
          passed: false,
          message: 'firebase_options.dart not found',
          recommendations: [
            'Run: flutterfire configure',
            'Ensure Firebase CLI is installed',
          ],
        );
      }

      // Validate google-services.json content
      final googleServicesContent = await googleServicesFile.readAsString();
      if (!googleServicesContent.contains('project_info') ||
          !googleServicesContent.contains('client')) {
        return ValidationResult(
          checkName: 'Firebase Configuration',
          passed: false,
          message: 'google-services.json appears to be invalid or incomplete',
          recommendations: [
            'Re-download google-services.json from Firebase Console',
            'Ensure the file is for the correct project',
          ],
        );
      }

      return ValidationResult(
        checkName: 'Firebase Configuration',
        passed: true,
        message: 'Firebase configuration files are present and valid',
        recommendations: [],
      );
    } catch (e) {
      return ValidationResult(
        checkName: 'Firebase Configuration',
        passed: false,
        message: 'Error validating Firebase configuration: $e',
        recommendations: [
          'Check file permissions',
          'Ensure Firebase configuration is complete',
        ],
      );
    }
  }

  /// Validates app versioning
  Future<ValidationResult> validateVersioning() async {
    Get.log('PlayStoreValidator: Validating versioning');

    try {
      final pubspecFile = File('pubspec.yaml');
      if (!await pubspecFile.exists()) {
        return ValidationResult(
          checkName: 'App Versioning',
          passed: false,
          message: 'pubspec.yaml not found',
          recommendations: [
            'Ensure pubspec.yaml exists in project root',
          ],
        );
      }

      final content = await pubspecFile.readAsString();

      // Check for version field
      final versionMatch =
          RegExp(r'version:\s*(\d+\.\d+\.\d+)\+(\d+)').firstMatch(content);
      if (versionMatch == null) {
        return ValidationResult(
          checkName: 'App Versioning',
          passed: false,
          message: 'Version not found or invalid format in pubspec.yaml',
          recommendations: [
            'Add version field in format: version: 1.0.0+1',
            'Format: MAJOR.MINOR.PATCH+BUILD_NUMBER',
          ],
        );
      }

      final versionName = versionMatch.group(1);
      final versionCode = versionMatch.group(2);

      if (versionName == null || versionCode == null) {
        return ValidationResult(
          checkName: 'App Versioning',
          passed: false,
          message: 'Version format is invalid',
          recommendations: [
            'Use format: version: 1.0.0+1',
          ],
        );
      }

      return ValidationResult(
        checkName: 'App Versioning',
        passed: true,
        message: 'Version is set to $versionName (build $versionCode)',
        recommendations: [],
      );
    } catch (e) {
      return ValidationResult(
        checkName: 'App Versioning',
        passed: false,
        message: 'Error validating versioning: $e',
        recommendations: [
          'Check pubspec.yaml format',
        ],
      );
    }
  }

  /// Validates build configuration
  Future<ValidationResult> validateBuildConfig() async {
    Get.log('PlayStoreValidator: Validating build configuration');

    try {
      final buildGradleFile = File('android/app/build.gradle.kts');
      if (!await buildGradleFile.exists()) {
        return ValidationResult(
          checkName: 'Build Configuration',
          passed: false,
          message: 'build.gradle.kts not found',
          recommendations: [
            'Ensure build.gradle.kts exists in android/app/',
          ],
        );
      }

      final content = await buildGradleFile.readAsString();

      // Check for required configurations
      final checks = {
        'multiDexEnabled': 'Multi-dex support',
        'isMinifyEnabled = true': 'Code shrinking (R8/ProGuard)',
        'isShrinkResources = true': 'Resource shrinking',
        'isCoreLibraryDesugaringEnabled = true': 'Core library desugaring',
      };

      final missingConfigs = <String>[];

      for (final entry in checks.entries) {
        if (!content.contains(entry.key)) {
          missingConfigs.add(entry.value);
        }
      }

      if (missingConfigs.isNotEmpty) {
        return ValidationResult(
          checkName: 'Build Configuration',
          passed: false,
          message: 'Missing build configurations: ${missingConfigs.join(", ")}',
          recommendations: missingConfigs
              .map((config) => 'Enable $config in build.gradle.kts')
              .toList(),
        );
      }

      return ValidationResult(
        checkName: 'Build Configuration',
        passed: true,
        message: 'Build configuration is properly set up',
        recommendations: [],
      );
    } catch (e) {
      return ValidationResult(
        checkName: 'Build Configuration',
        passed: false,
        message: 'Error validating build configuration: $e',
        recommendations: [
          'Check build.gradle.kts format',
        ],
      );
    }
  }

  /// Validates target SDK version
  Future<ValidationResult> validateTargetSDK() async {
    Get.log('PlayStoreValidator: Validating target SDK');

    try {
      final buildGradleFile = File('android/app/build.gradle.kts');
      if (!await buildGradleFile.exists()) {
        return ValidationResult(
          checkName: 'Target SDK Version',
          passed: false,
          message: 'build.gradle.kts not found',
          recommendations: [
            'Ensure build.gradle.kts exists in android/app/',
          ],
        );
      }

      final content = await buildGradleFile.readAsString();

      // Check target SDK version
      final targetSdkMatch =
          RegExp(r'targetSdk\s*=\s*(\d+)').firstMatch(content);
      if (targetSdkMatch == null) {
        return ValidationResult(
          checkName: 'Target SDK Version',
          passed: false,
          message: 'targetSdk not found in build.gradle.kts',
          recommendations: [
            'Set targetSdk in defaultConfig section',
          ],
        );
      }

      final targetSdk = int.tryParse(targetSdkMatch.group(1) ?? '0') ?? 0;

      // Play Store requires API 34+ (as of 2024)
      if (targetSdk < 34) {
        return ValidationResult(
          checkName: 'Target SDK Version',
          passed: false,
          message: 'Target SDK is $targetSdk, but Play Store requires API 34+',
          recommendations: [
            'Update targetSdk to 34 or higher',
            'Test app with new target SDK version',
          ],
        );
      }

      return ValidationResult(
        checkName: 'Target SDK Version',
        passed: true,
        message: 'Target SDK is $targetSdk (meets Play Store requirement)',
        recommendations: [],
      );
    } catch (e) {
      return ValidationResult(
        checkName: 'Target SDK Version',
        passed: false,
        message: 'Error validating target SDK: $e',
        recommendations: [
          'Check build.gradle.kts format',
        ],
      );
    }
  }

  /// Validates ProGuard rules configuration
  Future<ValidationResult> validateProguardRules() async {
    Get.log('PlayStoreValidator: Validating ProGuard rules');

    try {
      final proguardFile = File('android/app/proguard-rules.pro');

      // ProGuard file is optional but recommended
      if (!await proguardFile.exists()) {
        return ValidationResult(
          checkName: 'ProGuard Rules',
          passed: true,
          message: 'ProGuard rules file not found (using default rules)',
          recommendations: [
            'Consider creating custom proguard-rules.pro for better optimization',
            'Add rules to preserve Firebase and WebRTC classes if needed',
          ],
        );
      }

      final content = await proguardFile.readAsString();

      // Check if file has some content
      if (content.trim().isEmpty) {
        return ValidationResult(
          checkName: 'ProGuard Rules',
          passed: true,
          message: 'ProGuard rules file is empty (using default rules)',
          recommendations: [
            'Add custom rules if experiencing issues with minified builds',
          ],
        );
      }

      return ValidationResult(
        checkName: 'ProGuard Rules',
        passed: true,
        message: 'ProGuard rules file exists with custom rules',
        recommendations: [],
      );
    } catch (e) {
      return ValidationResult(
        checkName: 'ProGuard Rules',
        passed: false,
        message: 'Error validating ProGuard rules: $e',
        recommendations: [
          'Check file permissions',
        ],
      );
    }
  }
}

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

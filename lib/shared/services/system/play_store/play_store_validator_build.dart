part of 'play_store_validator.dart';

extension PlayStoreValidatorBuild on PlayStoreValidator {
  /// Validates build configuration
  Future<ValidationResult> validateBuildConfig() async {
    AppResources.log('PlayStoreValidator: Validating build configuration');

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
    AppResources.log('PlayStoreValidator: Validating target SDK');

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
}

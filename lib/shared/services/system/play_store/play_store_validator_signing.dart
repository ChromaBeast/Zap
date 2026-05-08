part of 'play_store_validator.dart';

extension PlayStoreValidatorSigning on PlayStoreValidator {
  /// Validates app signing configuration
  Future<ValidationResult> validateSigningConfig() async {
    AppResources.log('PlayStoreValidator: Validating signing configuration');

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

  /// Validates app versioning
  Future<ValidationResult> validateVersioning() async {
    AppResources.log('PlayStoreValidator: Validating versioning');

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
}

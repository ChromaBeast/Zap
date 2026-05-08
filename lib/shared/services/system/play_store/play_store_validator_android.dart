part of 'play_store_validator.dart';

extension PlayStoreValidatorAndroid on PlayStoreValidator {
  /// Validates required permissions in AndroidManifest.xml
  Future<ValidationResult> validatePermissions() async {
    AppResources.log('PlayStoreValidator: Validating permissions');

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

      // Required permissions for AppResources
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

  /// Validates ProGuard rules configuration
  Future<ValidationResult> validateProguardRules() async {
    AppResources.log('PlayStoreValidator: Validating ProGuard rules');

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

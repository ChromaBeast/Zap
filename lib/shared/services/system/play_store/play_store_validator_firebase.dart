part of 'play_store_validator.dart';

extension PlayStoreValidatorFirebase on PlayStoreValidator {
  /// Validates Firebase configuration files
  Future<ValidationResult> validateFirebaseConfig() async {
    AppResources.log('PlayStoreValidator: Validating Firebase configuration');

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
}

import 'dart:io';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/models/play_store_validation_models.dart';
export 'package:zap/shared/models/play_store_validation_models.dart';

part 'play_store_validator_signing.dart';
part 'play_store_validator_build.dart';
part 'play_store_validator_android.dart';
part 'play_store_validator_firebase.dart';

/// Validates all Play Store release requirements for Android.
///
/// This service performs comprehensive validation checks to ensure the
/// application meets all technical requirements for Play Store publication.
class PlayStoreValidator extends AppResource {
  /// Validates all Play Store requirements and generates a report
  Future<ValidationReport> validateAll() async {
    AppResources.log('PlayStoreValidator: Starting comprehensive validation');

    final results = <ValidationResult>[];

    // Run all validation checks
    results.add(await validateSigningConfig());
    results.add(await validatePermissions());
    results.add(await validateFirebaseConfig());
    results.add(await validateVersioning());
    results.add(await validateBuildConfig());
    results.add(await validateTargetSDK());
    results.add(await validateProguardRules());

    AppResources.log(
        'PlayStoreValidator: Validation complete - ${results.length} checks performed');

    return ValidationReport(results: results);
  }
}

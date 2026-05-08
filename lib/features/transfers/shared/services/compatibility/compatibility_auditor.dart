import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/models/compatibility_models.dart';
export 'package:zap/shared/models/compatibility_models.dart';

part 'compatibility_auditor_cloud.dart';
part 'compatibility_auditor_local.dart';

/// Analyzes and documents feature compatibility across platforms.
///
/// This service audits all application features and generates a comprehensive
/// feature matrix documenting compatibility status for Android, iOS, and Windows.
class CompatibilityAuditor extends AppResource {
  /// Audits all features and generates a complete feature matrix
  Future<FeatureMatrix> auditAllFeatures() async {
    AppResources.log('CompatibilityAuditor: Starting comprehensive audit');

    final features = <String, PlatformCompatibility>{};

    // Audit all feature categories
    features.addAll(await auditFirebaseServices());
    features.addAll(await auditWebRTC());
    features.addAll(await auditQRModule());
    features.addAll(await auditFileSystem());
    features.addAll(await auditNotifications());
    features.addAll(await auditPermissions());
    features.addAll(await auditDatabase());
    features.addAll(await auditDeviceAndNetworkInfo());

    AppResources.log(
        'CompatibilityAuditor: Audit complete - ${features.length} features analyzed');

    return FeatureMatrix(features: features);
  }
}

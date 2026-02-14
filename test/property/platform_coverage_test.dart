import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/services/compatibility_auditor.dart';

/// **Feature: cross-platform-compatibility, Property 2: Platform Coverage**
///
/// **Validates: Requirements 1.2, 1.3, 1.4, 1.5, 1.6, 1.7, 1.8**
///
/// Property: For any feature analyzed in the compatibility audit, the analysis
/// SHALL include compatibility status for all target platforms: Android, iOS,
/// and Windows.
void main() {
  group('Property 2: Platform Coverage', () {
    late CompatibilityAuditor auditor;

    setUp(() {
      auditor = CompatibilityAuditor();
    });

    test('every feature has Android status defined', () async {
      final matrix = await auditor.auditAllFeatures();

      for (final entry in matrix.features.entries) {
        final feature = entry.value;
        expect(
          feature.androidStatus,
          isNotNull,
          reason: '${feature.featureName} must have Android status',
        );
      }
    });

    test('every feature has iOS status defined', () async {
      final matrix = await auditor.auditAllFeatures();

      for (final entry in matrix.features.entries) {
        final feature = entry.value;
        expect(
          feature.iosStatus,
          isNotNull,
          reason: '${feature.featureName} must have iOS status',
        );
      }
    });

    test('every feature has Windows status defined', () async {
      final matrix = await auditor.auditAllFeatures();

      for (final entry in matrix.features.entries) {
        final feature = entry.value;
        expect(
          feature.windowsStatus,
          isNotNull,
          reason: '${feature.featureName} must have Windows status',
        );
      }
    });

    test('every feature has all three platform statuses defined', () async {
      final matrix = await auditor.auditAllFeatures();

      for (final entry in matrix.features.entries) {
        final feature = entry.value;
        
        // Verify all three platforms have status
        expect(
          feature.androidStatus,
          isNotNull,
          reason: '${feature.featureName} must have Android status',
        );
        expect(
          feature.iosStatus,
          isNotNull,
          reason: '${feature.featureName} must have iOS status',
        );
        expect(
          feature.windowsStatus,
          isNotNull,
          reason: '${feature.featureName} must have Windows status',
        );
      }
    });

    test('platform coverage property holds for Firebase services', () async {
      final firebaseFeatures = await auditor.auditFirebaseServices();

      for (final entry in firebaseFeatures.entries) {
        final feature = entry.value;
        
        expect(
          feature.androidStatus,
          isNotNull,
          reason: '${feature.featureName} must have Android status',
        );
        expect(
          feature.iosStatus,
          isNotNull,
          reason: '${feature.featureName} must have iOS status',
        );
        expect(
          feature.windowsStatus,
          isNotNull,
          reason: '${feature.featureName} must have Windows status',
        );
      }
    });

    test('platform coverage property holds for WebRTC features', () async {
      final webrtcFeatures = await auditor.auditWebRTC();

      for (final entry in webrtcFeatures.entries) {
        final feature = entry.value;
        
        expect(
          feature.androidStatus,
          isNotNull,
          reason: '${feature.featureName} must have Android status',
        );
        expect(
          feature.iosStatus,
          isNotNull,
          reason: '${feature.featureName} must have iOS status',
        );
        expect(
          feature.windowsStatus,
          isNotNull,
          reason: '${feature.featureName} must have Windows status',
        );
      }
    });

    test('platform coverage property holds for QR Module features', () async {
      final qrFeatures = await auditor.auditQRModule();

      for (final entry in qrFeatures.entries) {
        final feature = entry.value;
        
        expect(
          feature.androidStatus,
          isNotNull,
          reason: '${feature.featureName} must have Android status',
        );
        expect(
          feature.iosStatus,
          isNotNull,
          reason: '${feature.featureName} must have iOS status',
        );
        expect(
          feature.windowsStatus,
          isNotNull,
          reason: '${feature.featureName} must have Windows status',
        );
      }
    });

    test('platform coverage property holds for File System features', () async {
      final fileSystemFeatures = await auditor.auditFileSystem();

      for (final entry in fileSystemFeatures.entries) {
        final feature = entry.value;
        
        expect(
          feature.androidStatus,
          isNotNull,
          reason: '${feature.featureName} must have Android status',
        );
        expect(
          feature.iosStatus,
          isNotNull,
          reason: '${feature.featureName} must have iOS status',
        );
        expect(
          feature.windowsStatus,
          isNotNull,
          reason: '${feature.featureName} must have Windows status',
        );
      }
    });

    test('platform coverage property holds for Notification features', () async {
      final notificationFeatures = await auditor.auditNotifications();

      for (final entry in notificationFeatures.entries) {
        final feature = entry.value;
        
        expect(
          feature.androidStatus,
          isNotNull,
          reason: '${feature.featureName} must have Android status',
        );
        expect(
          feature.iosStatus,
          isNotNull,
          reason: '${feature.featureName} must have iOS status',
        );
        expect(
          feature.windowsStatus,
          isNotNull,
          reason: '${feature.featureName} must have Windows status',
        );
      }
    });

    test('platform coverage property holds for Permission features', () async {
      final permissionFeatures = await auditor.auditPermissions();

      for (final entry in permissionFeatures.entries) {
        final feature = entry.value;
        
        expect(
          feature.androidStatus,
          isNotNull,
          reason: '${feature.featureName} must have Android status',
        );
        expect(
          feature.iosStatus,
          isNotNull,
          reason: '${feature.featureName} must have iOS status',
        );
        expect(
          feature.windowsStatus,
          isNotNull,
          reason: '${feature.featureName} must have Windows status',
        );
      }
    });

    test('platform coverage property holds for Database features', () async {
      final databaseFeatures = await auditor.auditDatabase();

      for (final entry in databaseFeatures.entries) {
        final feature = entry.value;
        
        expect(
          feature.androidStatus,
          isNotNull,
          reason: '${feature.featureName} must have Android status',
        );
        expect(
          feature.iosStatus,
          isNotNull,
          reason: '${feature.featureName} must have iOS status',
        );
        expect(
          feature.windowsStatus,
          isNotNull,
          reason: '${feature.featureName} must have Windows status',
        );
      }
    });

    test('platform coverage property holds for Device/Network Info features', () async {
      final deviceNetworkFeatures = await auditor.auditDeviceAndNetworkInfo();

      for (final entry in deviceNetworkFeatures.entries) {
        final feature = entry.value;
        
        expect(
          feature.androidStatus,
          isNotNull,
          reason: '${feature.featureName} must have Android status',
        );
        expect(
          feature.iosStatus,
          isNotNull,
          reason: '${feature.featureName} must have iOS status',
        );
        expect(
          feature.windowsStatus,
          isNotNull,
          reason: '${feature.featureName} must have Windows status',
        );
      }
    });

    test('platform coverage is consistent across multiple audit runs', () async {
      // Run audit multiple times
      for (int i = 0; i < 3; i++) {
        final matrix = await auditor.auditAllFeatures();

        // Every feature must have all three platform statuses
        for (final entry in matrix.features.entries) {
          final feature = entry.value;
          
          expect(
            feature.androidStatus,
            isNotNull,
            reason: 'Run $i: ${feature.featureName} must have Android status',
          );
          expect(
            feature.iosStatus,
            isNotNull,
            reason: 'Run $i: ${feature.featureName} must have iOS status',
          );
          expect(
            feature.windowsStatus,
            isNotNull,
            reason: 'Run $i: ${feature.featureName} must have Windows status',
          );
        }
      }
    });
  });
}

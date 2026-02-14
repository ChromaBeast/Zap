import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/services/compatibility_auditor.dart';

/// **Feature: cross-platform-compatibility, Property 1: Audit Completeness**
///
/// **Validates: Requirements 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7, 1.8**
///
/// Property: For any compatibility audit run, the audit output SHALL include
/// analysis for all feature categories: Firebase services (Auth, RTDB, Firestore,
/// Functions, Messaging, App Check), WebRTC, QR Module, File System, Notifications,
/// Permissions, Database, and Device/Network Info.
void main() {
  group('Property 1: Audit Completeness', () {
    late CompatibilityAuditor auditor;

    setUp(() {
      auditor = CompatibilityAuditor();
    });

    test('audit output includes all required Firebase service features', () async {
      final matrix = await auditor.auditAllFeatures();

      // Firebase services that must be present
      final requiredFirebaseFeatures = [
        'Firebase Auth',
        'Firebase Realtime Database',
        'Firebase Firestore',
        'Firebase Functions',
        'Firebase Messaging',
        'Firebase App Check',
      ];

      for (final feature in requiredFirebaseFeatures) {
        expect(
          matrix.features.containsKey(feature),
          isTrue,
          reason: 'Audit must include $feature',
        );
      }
    });

    test('audit output includes WebRTC features', () async {
      final matrix = await auditor.auditAllFeatures();

      final requiredWebRTCFeatures = [
        'WebRTC P2P Connections',
        'WebRTC File Transfer',
      ];

      for (final feature in requiredWebRTCFeatures) {
        expect(
          matrix.features.containsKey(feature),
          isTrue,
          reason: 'Audit must include $feature',
        );
      }
    });

    test('audit output includes QR Module features', () async {
      final matrix = await auditor.auditAllFeatures();

      final requiredQRFeatures = [
        'QR Code Scanning',
        'QR Code Generation',
      ];

      for (final feature in requiredQRFeatures) {
        expect(
          matrix.features.containsKey(feature),
          isTrue,
          reason: 'Audit must include $feature',
        );
      }
    });

    test('audit output includes File System features', () async {
      final matrix = await auditor.auditAllFeatures();

      final requiredFileSystemFeatures = [
        'File Picker',
        'Share Handler',
        'File Path Handling',
      ];

      for (final feature in requiredFileSystemFeatures) {
        expect(
          matrix.features.containsKey(feature),
          isTrue,
          reason: 'Audit must include $feature',
        );
      }
    });

    test('audit output includes Notification features', () async {
      final matrix = await auditor.auditAllFeatures();

      final requiredNotificationFeatures = [
        'Local Notifications',
        'Push Notifications',
      ];

      for (final feature in requiredNotificationFeatures) {
        expect(
          matrix.features.containsKey(feature),
          isTrue,
          reason: 'Audit must include $feature',
        );
      }
    });

    test('audit output includes Permission features', () async {
      final matrix = await auditor.auditAllFeatures();

      final requiredPermissionFeatures = [
        'Camera Permission',
        'Storage Permission',
        'Notification Permission',
      ];

      for (final feature in requiredPermissionFeatures) {
        expect(
          matrix.features.containsKey(feature),
          isTrue,
          reason: 'Audit must include $feature',
        );
      }
    });

    test('audit output includes Database features', () async {
      final matrix = await auditor.auditAllFeatures();

      final requiredDatabaseFeatures = [
        'Local Database (Drift)',
        'Database Migrations',
      ];

      for (final feature in requiredDatabaseFeatures) {
        expect(
          matrix.features.containsKey(feature),
          isTrue,
          reason: 'Audit must include $feature',
        );
      }
    });

    test('audit output includes Device and Network Info features', () async {
      final matrix = await auditor.auditAllFeatures();

      final requiredDeviceNetworkFeatures = [
        'Device Info',
        'Network Info',
      ];

      for (final feature in requiredDeviceNetworkFeatures) {
        expect(
          matrix.features.containsKey(feature),
          isTrue,
          reason: 'Audit must include $feature',
        );
      }
    });

    test('complete audit includes all feature categories in a single run', () async {
      final matrix = await auditor.auditAllFeatures();

      // All required features across all categories
      final allRequiredFeatures = [
        // Firebase services
        'Firebase Auth',
        'Firebase Realtime Database',
        'Firebase Firestore',
        'Firebase Functions',
        'Firebase Messaging',
        'Firebase App Check',
        // WebRTC
        'WebRTC P2P Connections',
        'WebRTC File Transfer',
        // QR Module
        'QR Code Scanning',
        'QR Code Generation',
        // File System
        'File Picker',
        'Share Handler',
        'File Path Handling',
        // Notifications
        'Local Notifications',
        'Push Notifications',
        // Permissions
        'Camera Permission',
        'Storage Permission',
        'Notification Permission',
        // Database
        'Local Database (Drift)',
        'Database Migrations',
        // Device/Network Info
        'Device Info',
        'Network Info',
      ];

      // Verify all required features are present
      for (final feature in allRequiredFeatures) {
        expect(
          matrix.features.containsKey(feature),
          isTrue,
          reason: 'Complete audit must include $feature',
        );
      }

      // Verify we have at least the minimum number of features
      expect(
        matrix.features.length,
        greaterThanOrEqualTo(allRequiredFeatures.length),
        reason: 'Audit should include at least ${allRequiredFeatures.length} features',
      );
    });

    test('audit completeness property holds across multiple runs', () async {
      // Run audit multiple times to ensure consistency
      for (int i = 0; i < 3; i++) {
        final matrix = await auditor.auditAllFeatures();

        // Minimum feature categories that must be present
        final categoryChecks = {
          'Firebase': (String key) => key.startsWith('Firebase'),
          'WebRTC': (String key) => key.contains('WebRTC'),
          'QR': (String key) => key.contains('QR'),
          'File': (String key) => key.contains('File') || key.contains('Share'),
          'Notification': (String key) => key.contains('Notification'),
          'Permission': (String key) => key.contains('Permission'),
          'Database': (String key) => key.contains('Database'),
          'Device/Network': (String key) => key.contains('Device') || key.contains('Network'),
        };

        for (final entry in categoryChecks.entries) {
          final categoryName = entry.key;
          final checkFunction = entry.value;

          final hasCategory = matrix.features.keys.any(checkFunction);
          expect(
            hasCategory,
            isTrue,
            reason: 'Audit run $i must include $categoryName features',
          );
        }
      }
    });
  });
}

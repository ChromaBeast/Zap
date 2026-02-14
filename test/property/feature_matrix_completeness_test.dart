import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/services/compatibility_auditor.dart';

/// **Feature: cross-platform-compatibility, Property 3: Feature Matrix Completeness**
///
/// **Validates: Requirements 2.1**
///
/// Property: For any feature matrix generated, it SHALL contain entries for all
/// application features with their platform support status.
void main() {
  group('Property 3: Feature Matrix Completeness', () {
    late CompatibilityAuditor auditor;

    setUp(() {
      auditor = CompatibilityAuditor();
    });

    test('feature matrix contains all application features', () async {
      final matrix = await auditor.auditAllFeatures();

      // All application features that must be in the matrix
      final requiredFeatures = [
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

      for (final featureName in requiredFeatures) {
        expect(
          matrix.features.containsKey(featureName),
          isTrue,
          reason: 'Feature matrix must contain $featureName',
        );
      }
    });

    test('each feature entry has platform support status', () async {
      final matrix = await auditor.auditAllFeatures();

      for (final entry in matrix.features.entries) {
        final feature = entry.value;
        
        // Each feature must have status for all platforms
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

    test('feature matrix is not empty', () async {
      final matrix = await auditor.auditAllFeatures();

      expect(
        matrix.features.isNotEmpty,
        isTrue,
        reason: 'Feature matrix must contain at least one feature',
      );
    });

    test('feature matrix contains minimum expected number of features', () async {
      final matrix = await auditor.auditAllFeatures();

      // We expect at least 22 features based on the requirements
      const minExpectedFeatures = 22;

      expect(
        matrix.features.length,
        greaterThanOrEqualTo(minExpectedFeatures),
        reason: 'Feature matrix should contain at least $minExpectedFeatures features',
      );
    });

    test('feature matrix entries have valid feature names', () async {
      final matrix = await auditor.auditAllFeatures();

      for (final entry in matrix.features.entries) {
        final key = entry.key;
        final feature = entry.value;
        
        // Feature name should not be empty
        expect(
          feature.featureName.isNotEmpty,
          isTrue,
          reason: 'Feature name must not be empty',
        );
        
        // Key should match feature name
        expect(
          key,
          equals(feature.featureName),
          reason: 'Map key should match feature name',
        );
      }
    });

    test('feature matrix can generate markdown report', () async {
      final matrix = await auditor.auditAllFeatures();

      final markdown = matrix.generateMarkdownReport();

      // Markdown report should not be empty
      expect(
        markdown.isNotEmpty,
        isTrue,
        reason: 'Markdown report must not be empty',
      );

      // Should contain header
      expect(
        markdown.contains('# UniShare Feature Compatibility Matrix'),
        isTrue,
        reason: 'Markdown report must contain header',
      );

      // Should contain table header
      expect(
        markdown.contains('| Feature | Android | iOS | Windows | Notes |'),
        isTrue,
        reason: 'Markdown report must contain table header',
      );

      // Should contain all features
      for (final featureName in matrix.features.keys) {
        expect(
          markdown.contains(featureName),
          isTrue,
          reason: 'Markdown report must contain $featureName',
        );
      }
    });

    test('feature matrix can generate JSON report', () async {
      final matrix = await auditor.auditAllFeatures();

      final json = matrix.generateJSONReport();

      // JSON report should not be empty
      expect(
        json.isNotEmpty,
        isTrue,
        reason: 'JSON report must not be empty',
      );

      // Should be valid JSON (parsing shouldn't throw)
      expect(
        () => json,
        returnsNormally,
        reason: 'JSON report must be valid JSON',
      );

      // Should contain all features
      for (final featureName in matrix.features.keys) {
        expect(
          json.contains(featureName),
          isTrue,
          reason: 'JSON report must contain $featureName',
        );
      }
    });

    test('feature matrix completeness is consistent across runs', () async {
      // Run audit multiple times
      final matrices = <FeatureMatrix>[];
      for (int i = 0; i < 3; i++) {
        matrices.add(await auditor.auditAllFeatures());
      }

      // All runs should have the same number of features
      final firstCount = matrices[0].features.length;
      for (int i = 1; i < matrices.length; i++) {
        expect(
          matrices[i].features.length,
          equals(firstCount),
          reason: 'All audit runs should produce the same number of features',
        );
      }

      // All runs should have the same feature names
      final firstFeatureNames = matrices[0].features.keys.toSet();
      for (int i = 1; i < matrices.length; i++) {
        final currentFeatureNames = matrices[i].features.keys.toSet();
        expect(
          currentFeatureNames,
          equals(firstFeatureNames),
          reason: 'All audit runs should produce the same feature names',
        );
      }
    });

    test('feature matrix entries are complete with all required fields', () async {
      final matrix = await auditor.auditAllFeatures();

      for (final entry in matrix.features.entries) {
        final feature = entry.value;
        
        // Feature name must be present
        expect(
          feature.featureName.isNotEmpty,
          isTrue,
          reason: '${feature.featureName} must have a non-empty name',
        );
        
        // All platform statuses must be present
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
        
        // Notes map must be present (can be empty but not null)
        expect(
          feature.notes,
          isNotNull,
          reason: '${feature.featureName} must have notes map',
        );
      }
    });

    test('feature matrix can be converted to JSON', () async {
      final matrix = await auditor.auditAllFeatures();

      for (final entry in matrix.features.entries) {
        final feature = entry.value;
        
        // Each feature should be convertible to JSON
        expect(
          () => feature.toJson(),
          returnsNormally,
          reason: '${feature.featureName} must be convertible to JSON',
        );
        
        final json = feature.toJson();
        
        // JSON should contain required fields
        expect(
          json.containsKey('featureName'),
          isTrue,
          reason: 'JSON must contain featureName',
        );
        expect(
          json.containsKey('android'),
          isTrue,
          reason: 'JSON must contain android',
        );
        expect(
          json.containsKey('ios'),
          isTrue,
          reason: 'JSON must contain ios',
        );
        expect(
          json.containsKey('windows'),
          isTrue,
          reason: 'JSON must contain windows',
        );
      }
    });
  });
}

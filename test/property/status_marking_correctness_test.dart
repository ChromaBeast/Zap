import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/services/compatibility_auditor.dart';

/// **Feature: cross-platform-compatibility, Property 4: Status Marking Correctness**
///
/// **Validates: Requirements 2.2, 2.3, 2.4**
///
/// Property: For any feature in the feature matrix, the platform status SHALL be
/// marked as "Supported" when fully functional, "Platform-Specific" when requiring
/// special implementation, or "Unsupported" when not available, and unsupported
/// features SHALL include graceful fallback documentation.
void main() {
  group('Property 4: Status Marking Correctness', () {
    late CompatibilityAuditor auditor;

    setUp(() {
      auditor = CompatibilityAuditor();
    });

    test('supported features are marked as supported', () async {
      final matrix = await auditor.auditAllFeatures();

      // Features that should be fully supported on all platforms
      final universalFeatures = [
        'Firebase Auth',
        'Firebase Firestore',
        'Firebase Functions',
        'WebRTC P2P Connections',
        'WebRTC File Transfer',
        'QR Code Generation',
        'File Picker',
        'Local Database (Drift)',
        'Database Migrations',
        'Device Info',
        'Network Info',
      ];

      for (final featureName in universalFeatures) {
        if (matrix.features.containsKey(featureName)) {
          final feature = matrix.features[featureName]!;
          
          // These features should be supported on Android
          expect(
            feature.androidStatus,
            equals(PlatformStatus.supported),
            reason: '$featureName should be supported on Android',
          );
          
          // These features should be supported on iOS
          expect(
            feature.iosStatus,
            equals(PlatformStatus.supported),
            reason: '$featureName should be supported on iOS',
          );
          
          // These features should be supported on Windows
          expect(
            feature.windowsStatus,
            equals(PlatformStatus.supported),
            reason: '$featureName should be supported on Windows',
          );
        }
      }
    });

    test('platform-specific features are marked correctly', () async {
      final matrix = await auditor.auditAllFeatures();

      // Firebase RTDB has platform-specific behavior (persistence)
      if (matrix.features.containsKey('Firebase Realtime Database')) {
        final rtdb = matrix.features['Firebase Realtime Database']!;
        
        // Android and iOS should be supported (with persistence)
        expect(
          rtdb.androidStatus,
          equals(PlatformStatus.supported),
          reason: 'RTDB should be supported on Android',
        );
        expect(
          rtdb.iosStatus,
          equals(PlatformStatus.supported),
          reason: 'RTDB should be supported on iOS',
        );
        
        // Windows should be platform-specific (no persistence)
        expect(
          rtdb.windowsStatus,
          equals(PlatformStatus.platformSpecific),
          reason: 'RTDB should be platform-specific on Windows (no persistence)',
        );
      }

      // Storage Permission has platform-specific behavior (API level)
      if (matrix.features.containsKey('Storage Permission')) {
        final storage = matrix.features['Storage Permission']!;
        
        // Android should be platform-specific (different permissions per API level)
        expect(
          storage.androidStatus,
          equals(PlatformStatus.platformSpecific),
          reason: 'Storage permission should be platform-specific on Android',
        );
      }

      // Share Handler has platform-specific behavior
      if (matrix.features.containsKey('Share Handler')) {
        final shareHandler = matrix.features['Share Handler']!;
        
        // Windows should be platform-specific (limited support)
        expect(
          shareHandler.windowsStatus,
          equals(PlatformStatus.platformSpecific),
          reason: 'Share Handler should be platform-specific on Windows',
        );
      }
    });

    test('unsupported features are marked as unsupported', () async {
      final matrix = await auditor.auditAllFeatures();

      // Features that should be unsupported on Windows
      final windowsUnsupportedFeatures = [
        'Firebase Messaging',
        'Firebase App Check',
        'QR Code Scanning',
        'Local Notifications',
        'Push Notifications',
        'Camera Permission',
        'Notification Permission',
      ];

      for (final featureName in windowsUnsupportedFeatures) {
        if (matrix.features.containsKey(featureName)) {
          final feature = matrix.features[featureName]!;
          
          expect(
            feature.windowsStatus,
            equals(PlatformStatus.unsupported),
            reason: '$featureName should be unsupported on Windows',
          );
        }
      }

      // Storage Permission should be unsupported on Windows
      if (matrix.features.containsKey('Storage Permission')) {
        final storage = matrix.features['Storage Permission']!;
        
        expect(
          storage.windowsStatus,
          equals(PlatformStatus.unsupported),
          reason: 'Storage Permission should be unsupported on Windows',
        );
      }
    });

    test('unsupported features include fallback documentation', () async {
      final matrix = await auditor.auditAllFeatures();

      for (final entry in matrix.features.entries) {
        final feature = entry.value;
        
        // Check Android unsupported features
        if (feature.androidStatus == PlatformStatus.unsupported) {
          final hasNote = feature.notes.containsKey('android') ||
              feature.notes.containsKey('all');
          expect(
            hasNote,
            isTrue,
            reason: '${feature.featureName} is unsupported on Android and must have documentation',
          );
        }
        
        // Check iOS unsupported features
        if (feature.iosStatus == PlatformStatus.unsupported) {
          final hasNote = feature.notes.containsKey('ios') ||
              feature.notes.containsKey('all');
          expect(
            hasNote,
            isTrue,
            reason: '${feature.featureName} is unsupported on iOS and must have documentation',
          );
        }
        
        // Check Windows unsupported features
        if (feature.windowsStatus == PlatformStatus.unsupported) {
          final hasNote = feature.notes.containsKey('windows') ||
              feature.notes.containsKey('all');
          expect(
            hasNote,
            isTrue,
            reason: '${feature.featureName} is unsupported on Windows and must have documentation',
          );
        }
      }
    });

    test('unsupported features mention fallback or alternative', () async {
      final matrix = await auditor.auditAllFeatures();

      // Check specific unsupported features for fallback documentation
      final unsupportedWithFallbacks = {
        'QR Code Scanning': 'windows',
        'Firebase Messaging': 'windows',
        'Local Notifications': 'windows',
        'Push Notifications': 'windows',
      };

      for (final entry in unsupportedWithFallbacks.entries) {
        final featureName = entry.key;
        final platform = entry.value;
        
        if (matrix.features.containsKey(featureName)) {
          final feature = matrix.features[featureName]!;
          final note = feature.notes[platform] ?? feature.notes['all'] ?? '';
          
          // Note should mention fallback, alternative, or explain unavailability
          final hasFallbackInfo = note.toLowerCase().contains('fallback') ||
              note.toLowerCase().contains('alternative') ||
              note.toLowerCase().contains('instead') ||
              note.toLowerCase().contains('not supported') ||
              note.toLowerCase().contains('unavailable');
          
          expect(
            hasFallbackInfo,
            isTrue,
            reason: '$featureName on $platform should document fallback or explain unavailability',
          );
        }
      }
    });

    test('status values are valid enum values', () async {
      final matrix = await auditor.auditAllFeatures();

      final validStatuses = [
        PlatformStatus.supported,
        PlatformStatus.platformSpecific,
        PlatformStatus.unsupported,
        PlatformStatus.untested,
      ];

      for (final entry in matrix.features.entries) {
        final feature = entry.value;
        
        expect(
          validStatuses.contains(feature.androidStatus),
          isTrue,
          reason: '${feature.featureName} Android status must be a valid enum value',
        );
        expect(
          validStatuses.contains(feature.iosStatus),
          isTrue,
          reason: '${feature.featureName} iOS status must be a valid enum value',
        );
        expect(
          validStatuses.contains(feature.windowsStatus),
          isTrue,
          reason: '${feature.featureName} Windows status must be a valid enum value',
        );
      }
    });

    test('platform-specific features have explanatory notes', () async {
      final matrix = await auditor.auditAllFeatures();

      for (final entry in matrix.features.entries) {
        final feature = entry.value;
        
        // Check Android platform-specific features
        if (feature.androidStatus == PlatformStatus.platformSpecific) {
          final hasNote = feature.notes.containsKey('android') ||
              feature.notes.containsKey('all');
          expect(
            hasNote,
            isTrue,
            reason: '${feature.featureName} is platform-specific on Android and must have notes',
          );
        }
        
        // Check iOS platform-specific features
        if (feature.iosStatus == PlatformStatus.platformSpecific) {
          final hasNote = feature.notes.containsKey('ios') ||
              feature.notes.containsKey('all');
          expect(
            hasNote,
            isTrue,
            reason: '${feature.featureName} is platform-specific on iOS and must have notes',
          );
        }
        
        // Check Windows platform-specific features
        if (feature.windowsStatus == PlatformStatus.platformSpecific) {
          final hasNote = feature.notes.containsKey('windows') ||
              feature.notes.containsKey('all');
          expect(
            hasNote,
            isTrue,
            reason: '${feature.featureName} is platform-specific on Windows and must have notes',
          );
        }
      }
    });

    test('status marking is consistent across multiple runs', () async {
      // Run audit multiple times
      final matrices = <FeatureMatrix>[];
      for (int i = 0; i < 3; i++) {
        matrices.add(await auditor.auditAllFeatures());
      }

      // Compare status marking across runs
      final firstMatrix = matrices[0];
      for (int i = 1; i < matrices.length; i++) {
        final currentMatrix = matrices[i];
        
        for (final featureName in firstMatrix.features.keys) {
          if (currentMatrix.features.containsKey(featureName)) {
            final firstFeature = firstMatrix.features[featureName]!;
            final currentFeature = currentMatrix.features[featureName]!;
            
            expect(
              currentFeature.androidStatus,
              equals(firstFeature.androidStatus),
              reason: '$featureName Android status should be consistent across runs',
            );
            expect(
              currentFeature.iosStatus,
              equals(firstFeature.iosStatus),
              reason: '$featureName iOS status should be consistent across runs',
            );
            expect(
              currentFeature.windowsStatus,
              equals(firstFeature.windowsStatus),
              reason: '$featureName Windows status should be consistent across runs',
            );
          }
        }
      }
    });
  });
}

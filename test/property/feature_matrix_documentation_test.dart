import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/services/compatibility_auditor.dart';

/// **Feature: cross-platform-compatibility, Property 5: Feature Matrix Documentation**
///
/// **Validates: Requirements 2.5**
///
/// Property: For any feature in the feature matrix that has platform-specific
/// limitations or requirements, the matrix SHALL include explanatory notes
/// describing those limitations.
void main() {
  group('Property 5: Feature Matrix Documentation', () {
    late CompatibilityAuditor auditor;

    setUp(() {
      auditor = CompatibilityAuditor();
    });

    test('features with platform-specific status have explanatory notes', () async {
      final matrix = await auditor.auditAllFeatures();

      for (final entry in matrix.features.entries) {
        final feature = entry.value;
        
        // If Android status is platform-specific, must have notes
        if (feature.androidStatus == PlatformStatus.platformSpecific) {
          final hasNote = feature.notes.containsKey('android') ||
              feature.notes.containsKey('all');
          expect(
            hasNote,
            isTrue,
            reason: '${feature.featureName} has platform-specific Android status and must have notes',
          );
          
          // Note should not be empty
          final note = feature.notes['android'] ?? feature.notes['all'] ?? '';
          expect(
            note.isNotEmpty,
            isTrue,
            reason: '${feature.featureName} Android note must not be empty',
          );
        }
        
        // If iOS status is platform-specific, must have notes
        if (feature.iosStatus == PlatformStatus.platformSpecific) {
          final hasNote = feature.notes.containsKey('ios') ||
              feature.notes.containsKey('all');
          expect(
            hasNote,
            isTrue,
            reason: '${feature.featureName} has platform-specific iOS status and must have notes',
          );
          
          // Note should not be empty
          final note = feature.notes['ios'] ?? feature.notes['all'] ?? '';
          expect(
            note.isNotEmpty,
            isTrue,
            reason: '${feature.featureName} iOS note must not be empty',
          );
        }
        
        // If Windows status is platform-specific, must have notes
        if (feature.windowsStatus == PlatformStatus.platformSpecific) {
          final hasNote = feature.notes.containsKey('windows') ||
              feature.notes.containsKey('all');
          expect(
            hasNote,
            isTrue,
            reason: '${feature.featureName} has platform-specific Windows status and must have notes',
          );
          
          // Note should not be empty
          final note = feature.notes['windows'] ?? feature.notes['all'] ?? '';
          expect(
            note.isNotEmpty,
            isTrue,
            reason: '${feature.featureName} Windows note must not be empty',
          );
        }
      }
    });

    test('features with unsupported status have explanatory notes', () async {
      final matrix = await auditor.auditAllFeatures();

      for (final entry in matrix.features.entries) {
        final feature = entry.value;
        
        // If Android status is unsupported, must have notes
        if (feature.androidStatus == PlatformStatus.unsupported) {
          final hasNote = feature.notes.containsKey('android') ||
              feature.notes.containsKey('all');
          expect(
            hasNote,
            isTrue,
            reason: '${feature.featureName} is unsupported on Android and must have notes',
          );
          
          // Note should not be empty
          final note = feature.notes['android'] ?? feature.notes['all'] ?? '';
          expect(
            note.isNotEmpty,
            isTrue,
            reason: '${feature.featureName} Android note must not be empty',
          );
        }
        
        // If iOS status is unsupported, must have notes
        if (feature.iosStatus == PlatformStatus.unsupported) {
          final hasNote = feature.notes.containsKey('ios') ||
              feature.notes.containsKey('all');
          expect(
            hasNote,
            isTrue,
            reason: '${feature.featureName} is unsupported on iOS and must have notes',
          );
          
          // Note should not be empty
          final note = feature.notes['ios'] ?? feature.notes['all'] ?? '';
          expect(
            note.isNotEmpty,
            isTrue,
            reason: '${feature.featureName} iOS note must not be empty',
          );
        }
        
        // If Windows status is unsupported, must have notes
        if (feature.windowsStatus == PlatformStatus.unsupported) {
          final hasNote = feature.notes.containsKey('windows') ||
              feature.notes.containsKey('all');
          expect(
            hasNote,
            isTrue,
            reason: '${feature.featureName} is unsupported on Windows and must have notes',
          );
          
          // Note should not be empty
          final note = feature.notes['windows'] ?? feature.notes['all'] ?? '';
          expect(
            note.isNotEmpty,
            isTrue,
            reason: '${feature.featureName} Windows note must not be empty',
          );
        }
      }
    });

    test('Firebase RTDB has notes explaining persistence limitations', () async {
      final matrix = await auditor.auditAllFeatures();

      if (matrix.features.containsKey('Firebase Realtime Database')) {
        final rtdb = matrix.features['Firebase Realtime Database']!;
        
        // Should have notes explaining persistence
        final windowsNote = rtdb.notes['windows'] ?? rtdb.notes['all'] ?? '';
        expect(
          windowsNote.toLowerCase().contains('persistence'),
          isTrue,
          reason: 'RTDB Windows note should explain persistence limitation',
        );
      }
    });

    test('Storage Permission has notes explaining API level differences', () async {
      final matrix = await auditor.auditAllFeatures();

      if (matrix.features.containsKey('Storage Permission')) {
        final storage = matrix.features['Storage Permission']!;
        
        // Should have notes explaining API level differences
        final androidNote = storage.notes['android'] ?? storage.notes['all'] ?? '';
        expect(
          androidNote.toLowerCase().contains('api') ||
              androidNote.contains('33') ||
              androidNote.toLowerCase().contains('read_media'),
          isTrue,
          reason: 'Storage Permission Android note should explain API level differences',
        );
      }
    });

    test('QR Scanning has notes explaining camera requirement', () async {
      final matrix = await auditor.auditAllFeatures();

      if (matrix.features.containsKey('QR Code Scanning')) {
        final qrScanning = matrix.features['QR Code Scanning']!;
        
        // Windows should have note explaining why it's unsupported
        final windowsNote = qrScanning.notes['windows'] ?? qrScanning.notes['all'] ?? '';
        expect(
          windowsNote.isNotEmpty,
          isTrue,
          reason: 'QR Scanning Windows note should explain unavailability',
        );
      }
    });

    test('Notification features have notes explaining platform support', () async {
      final matrix = await auditor.auditAllFeatures();

      if (matrix.features.containsKey('Local Notifications')) {
        final localNotif = matrix.features['Local Notifications']!;
        
        // Windows should have note explaining fallback
        final windowsNote = localNotif.notes['windows'] ?? localNotif.notes['all'] ?? '';
        expect(
          windowsNote.isNotEmpty,
          isTrue,
          reason: 'Local Notifications Windows note should explain fallback',
        );
      }

      if (matrix.features.containsKey('Push Notifications')) {
        final pushNotif = matrix.features['Push Notifications']!;
        
        // Windows should have note explaining fallback
        final windowsNote = pushNotif.notes['windows'] ?? pushNotif.notes['all'] ?? '';
        expect(
          windowsNote.isNotEmpty,
          isTrue,
          reason: 'Push Notifications Windows note should explain fallback',
        );
      }
    });

    test('all features have at least one note', () async {
      final matrix = await auditor.auditAllFeatures();

      for (final entry in matrix.features.entries) {
        final feature = entry.value;
        
        expect(
          feature.notes.isNotEmpty,
          isTrue,
          reason: '${feature.featureName} must have at least one note',
        );
        
        // At least one note should be non-empty
        final hasNonEmptyNote = feature.notes.values.any((note) => note.isNotEmpty);
        expect(
          hasNonEmptyNote,
          isTrue,
          reason: '${feature.featureName} must have at least one non-empty note',
        );
      }
    });

    test('notes are descriptive and informative', () async {
      final matrix = await auditor.auditAllFeatures();

      for (final entry in matrix.features.entries) {
        final feature = entry.value;
        
        for (final noteEntry in feature.notes.entries) {
          final platform = noteEntry.key;
          final note = noteEntry.value;
          
          if (note.isNotEmpty) {
            // Notes should be at least somewhat descriptive (more than 10 chars)
            expect(
              note.length,
              greaterThan(10),
              reason: '${feature.featureName} $platform note should be descriptive',
            );
          }
        }
      }
    });

    test('markdown report includes all notes', () async {
      final matrix = await auditor.auditAllFeatures();
      final markdown = matrix.generateMarkdownReport();

      for (final entry in matrix.features.entries) {
        final feature = entry.value;
        
        // Check that notes appear in markdown
        for (final noteEntry in feature.notes.entries) {
          final note = noteEntry.value;
          
          if (note.isNotEmpty && note.length > 20) {
            // For longer notes, check if at least part of it appears
            final noteWords = note.split(' ').take(3).join(' ');
            expect(
              markdown.contains(noteWords) || markdown.contains(note),
              isTrue,
              reason: 'Markdown should include notes for ${feature.featureName}',
            );
          }
        }
      }
    });

    test('JSON report includes all notes', () async {
      final matrix = await auditor.auditAllFeatures();
      final json = matrix.generateJSONReport();

      for (final entry in matrix.features.entries) {
        final feature = entry.value;
        
        // Check that feature appears in JSON
        expect(
          json.contains(feature.featureName),
          isTrue,
          reason: 'JSON should include ${feature.featureName}',
        );
      }
    });

    test('documentation is consistent across multiple runs', () async {
      // Run audit multiple times
      final matrices = <FeatureMatrix>[];
      for (int i = 0; i < 3; i++) {
        matrices.add(await auditor.auditAllFeatures());
      }

      // Compare notes across runs
      final firstMatrix = matrices[0];
      for (int i = 1; i < matrices.length; i++) {
        final currentMatrix = matrices[i];
        
        for (final featureName in firstMatrix.features.keys) {
          if (currentMatrix.features.containsKey(featureName)) {
            final firstFeature = firstMatrix.features[featureName]!;
            final currentFeature = currentMatrix.features[featureName]!;
            
            // Notes should be consistent
            expect(
              currentFeature.notes.keys.toSet(),
              equals(firstFeature.notes.keys.toSet()),
              reason: '$featureName notes keys should be consistent across runs',
            );
            
            for (final key in firstFeature.notes.keys) {
              expect(
                currentFeature.notes[key],
                equals(firstFeature.notes[key]),
                reason: '$featureName $key note should be consistent across runs',
              );
            }
          }
        }
      }
    });

    test('features with limitations have detailed explanations', () async {
      final matrix = await auditor.auditAllFeatures();

      // Features known to have limitations
      final featuresWithLimitations = [
        'Firebase Realtime Database',
        'Storage Permission',
        'Share Handler',
        'Notification Permission',
      ];

      for (final featureName in featuresWithLimitations) {
        if (matrix.features.containsKey(featureName)) {
          final feature = matrix.features[featureName]!;
          
          // Should have detailed notes (at least one note > 30 chars)
          final hasDetailedNote = feature.notes.values.any((note) => note.length > 30);
          expect(
            hasDetailedNote,
            isTrue,
            reason: '$featureName should have detailed explanatory notes',
          );
        }
      }
    });
  });
}

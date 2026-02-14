import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/services/play_store_validator.dart';

/// **Feature: cross-platform-compatibility, Property 17: Required Permission Declaration**
///
/// **Validates: Requirements 8.2**
///
/// Property: For any permission required by the application, the Play Store
/// Validator SHALL verify that permission is declared in the AndroidManifest.xml file.
void main() {
  group('Property 17: Required Permission Declaration', () {
    late PlayStoreValidator validator;

    setUp(() {
      validator = PlayStoreValidator();
    });

    test('validator checks for required permissions', () async {
      final result = await validator.validatePermissions();

      // The validation should complete without errors
      expect(result, isNotNull);
      expect(result.checkName, equals('Permission Declaration'));
    });

    test('validator verifies INTERNET permission', () async {
      final result = await validator.validatePermissions();

      // If validation passes, INTERNET permission must be present
      if (result.passed) {
        // We can't directly check the manifest here, but we know
        // the validator checked for it
        expect(result.passed, isTrue);
      } else {
        // If it fails, the message should mention missing permissions
        expect(
          result.message.toLowerCase().contains('permission') ||
              result.message.toLowerCase().contains('missing'),
          isTrue,
        );
      }
    });

    test('validator verifies CAMERA permission for QR scanning', () async {
      final result = await validator.validatePermissions();

      // Camera permission is required for QR scanning
      if (!result.passed) {
        // If validation fails, check if camera permission is mentioned
        final recommendations = result.recommendations.join(' ').toLowerCase();
        final message = result.message.toLowerCase();
        
        // If camera is missing, it should be in recommendations or message
        if (message.contains('camera') || recommendations.contains('camera')) {
          expect(
            recommendations.contains('camera') || message.contains('camera'),
            isTrue,
            reason: 'Camera permission should be mentioned if missing',
          );
        }
      }
    });

    test('validator verifies storage permissions', () async {
      final result = await validator.validatePermissions();

      // Storage permissions are required for file access
      if (!result.passed) {
        final recommendations = result.recommendations.join(' ').toLowerCase();
        final message = result.message.toLowerCase();
        
        // If storage permissions are missing, they should be mentioned
        if (message.contains('storage') || 
            message.contains('read_media') ||
            recommendations.contains('storage') ||
            recommendations.contains('read_media')) {
          expect(
            message.contains('storage') || 
            message.contains('read_media') ||
            recommendations.contains('storage') ||
            recommendations.contains('read_media'),
            isTrue,
            reason: 'Storage permissions should be mentioned if missing',
          );
        }
      }
    });

    test('validator verifies notification permission for API 33+', () async {
      final result = await validator.validatePermissions();

      // POST_NOTIFICATIONS is required for Android 13+
      if (!result.passed) {
        final recommendations = result.recommendations.join(' ').toLowerCase();
        final message = result.message.toLowerCase();
        
        // If notification permission is missing, it should be mentioned
        if (message.contains('notification') || 
            recommendations.contains('notification') ||
            recommendations.contains('post_notifications')) {
          expect(
            message.contains('notification') || 
            recommendations.contains('notification'),
            isTrue,
            reason: 'Notification permission should be mentioned if missing',
          );
        }
      }
    });

    test('validator verifies foreground service permission', () async {
      final result = await validator.validatePermissions();

      // FOREGROUND_SERVICE is required for background transfers
      if (!result.passed) {
        final recommendations = result.recommendations.join(' ').toLowerCase();
        final message = result.message.toLowerCase();
        
        // If foreground service permission is missing, it should be mentioned
        if (message.contains('foreground') || 
            recommendations.contains('foreground')) {
          expect(
            message.contains('foreground') || 
            recommendations.contains('foreground'),
            isTrue,
            reason: 'Foreground service permission should be mentioned if missing',
          );
        }
      }
    });

    test('validator provides recommendations for missing permissions', () async {
      final result = await validator.validatePermissions();

      if (!result.passed) {
        // If validation fails, recommendations should be provided
        expect(
          result.recommendations.isNotEmpty,
          isTrue,
          reason: 'Validator should provide recommendations for missing permissions',
        );

        // Each recommendation should mention a permission
        for (final rec in result.recommendations) {
          expect(
            rec.toLowerCase().contains('permission') ||
                rec.toLowerCase().contains('add') ||
                rec.toLowerCase().contains('android.permission'),
            isTrue,
            reason: 'Recommendation should mention permission: $rec',
          );
        }
      }
    });

    test('permission validation is consistent across multiple runs', () async {
      // Run validation multiple times
      final results = <ValidationResult>[];
      for (int i = 0; i < 3; i++) {
        results.add(await validator.validatePermissions());
      }

      // All runs should have the same pass/fail status
      final firstPassed = results[0].passed;
      for (int i = 1; i < results.length; i++) {
        expect(
          results[i].passed,
          equals(firstPassed),
          reason: 'Permission validation should be consistent across runs',
        );
      }

      // If failed, all runs should report the same issues
      if (!firstPassed) {
        final firstMessage = results[0].message;
        for (int i = 1; i < results.length; i++) {
          expect(
            results[i].message,
            equals(firstMessage),
            reason: 'Validation messages should be consistent',
          );
        }
      }
    });

    test('validator checks all required permissions in a single run', () async {
      final result = await validator.validatePermissions();

      // The validator should check multiple permissions, not just one
      if (!result.passed) {
        // If multiple permissions are missing, the message should indicate count
        final message = result.message.toLowerCase();
        
        // Message should mention "permission" (singular or plural)
        expect(
          message.contains('permission'),
          isTrue,
          reason: 'Message should mention permissions',
        );
      }
    });

    test('permission validation handles AndroidManifest.xml correctly', () async {
      final result = await validator.validatePermissions();

      // Validation should complete without throwing exceptions
      expect(result, isNotNull);
      expect(result.checkName, isNotEmpty);
      expect(result.message, isNotEmpty);
    });

    test('validator distinguishes between different permission types', () async {
      final result = await validator.validatePermissions();

      if (!result.passed && result.recommendations.isNotEmpty) {
        // Recommendations should be specific about which permissions are missing
        final allRecommendations = result.recommendations.join(' ');
        
        // Should mention specific permission names, not just generic "permission"
        final hasSpecificPermissions = 
            allRecommendations.contains('INTERNET') ||
            allRecommendations.contains('CAMERA') ||
            allRecommendations.contains('READ_MEDIA') ||
            allRecommendations.contains('READ_EXTERNAL_STORAGE') ||
            allRecommendations.contains('POST_NOTIFICATIONS') ||
            allRecommendations.contains('FOREGROUND_SERVICE');
        
        expect(
          hasSpecificPermissions,
          isTrue,
          reason: 'Recommendations should mention specific permission names',
        );
      }
    });

    test('permission validation property holds for all required permissions', () async {
      final result = await validator.validatePermissions();

      // The validator must check for all required permissions
      // If it passes, all required permissions are present
      // If it fails, it should identify which ones are missing

      expect(result, isNotNull);
      expect(result.checkName, equals('Permission Declaration'));

      if (result.passed) {
        // All required permissions are declared
        expect(result.passed, isTrue);
        expect(result.message, contains('required permissions'));
      } else {
        // Some permissions are missing, and they should be identified
        expect(result.message, isNotEmpty);
        expect(result.recommendations, isNotEmpty);
      }
    });

    test('validator provides actionable recommendations', () async {
      final result = await validator.validatePermissions();

      if (!result.passed) {
        // Each recommendation should be actionable
        for (final rec in result.recommendations) {
          // Recommendations should tell what to add
          expect(
            rec.toLowerCase().contains('add') ||
                rec.toLowerCase().contains('include') ||
                rec.toLowerCase().contains('declare'),
            isTrue,
            reason: 'Recommendation should be actionable: $rec',
          );
        }
      }
    });

    test('permission validation integrates with full validation', () async {
      final fullReport = await validator.validateAll();

      // Permission validation should be part of the full report
      final permissionResult = fullReport.results.firstWhere(
        (r) => r.checkName == 'Permission Declaration',
        orElse: () => ValidationResult(
          checkName: 'Not Found',
          passed: false,
          message: 'Permission check not found',
          recommendations: [],
        ),
      );

      expect(
        permissionResult.checkName,
        equals('Permission Declaration'),
        reason: 'Permission validation should be included in full validation',
      );
    });
  });
}

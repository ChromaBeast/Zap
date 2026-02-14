import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/utils/platform_detector.dart';
import 'package:unishare_app/core/utils/capability_detector.dart';

void main() {
  group('Property 6: Firebase App Check Platform Restriction', () {
    // Feature: cross-platform-compatibility, Property 6: Firebase App Check Platform Restriction
    // **Validates: Requirements 3.1**
    test('Firebase App Check support should be enabled only for Android, iOS, and macOS', () {
      // This property test verifies that Firebase App Check initialization
      // is enabled if and only if the platform is Android, iOS, or macOS.
      
      // Get the current platform's App Check support status
      final hasAppCheckSupport = CapabilityDetector.hasFirebaseAppCheckSupport();
      
      // Determine if the current platform should support App Check
      final shouldSupportAppCheck = PlatformDetector.isAndroid ||
          PlatformDetector.isIOS ||
          PlatformDetector.isMacOS;
      
      // Verify the property: App Check support matches expected platform support
      expect(
        hasAppCheckSupport,
        equals(shouldSupportAppCheck),
        reason: 'Firebase App Check should be supported if and only if '
            'the platform is Android, iOS, or macOS. '
            'Current platform: ${PlatformDetector.platformName}, '
            'Has support: $hasAppCheckSupport, '
            'Should have support: $shouldSupportAppCheck',
      );
    });

    test('Firebase App Check support is consistent across multiple calls', () {
      // Verify that the App Check support detection is deterministic
      // and returns consistent results across multiple invocations
      
      for (int i = 0; i < 100; i++) {
        final result1 = CapabilityDetector.hasFirebaseAppCheckSupport();
        final result2 = CapabilityDetector.hasFirebaseAppCheckSupport();
        
        expect(
          result1,
          equals(result2),
          reason: 'Firebase App Check support detection should be consistent '
              'on iteration $i',
        );
      }
    });

    test('Firebase App Check support aligns with platform detection', () {
      // Verify that App Check support is correctly derived from platform detection
      
      final hasAppCheckSupport = CapabilityDetector.hasFirebaseAppCheckSupport();
      
      // If platform is Android, iOS, or macOS, App Check should be supported
      if (PlatformDetector.isAndroid) {
        expect(
          hasAppCheckSupport,
          isTrue,
          reason: 'Firebase App Check should be supported on Android',
        );
      } else if (PlatformDetector.isIOS) {
        expect(
          hasAppCheckSupport,
          isTrue,
          reason: 'Firebase App Check should be supported on iOS',
        );
      } else if (PlatformDetector.isMacOS) {
        expect(
          hasAppCheckSupport,
          isTrue,
          reason: 'Firebase App Check should be supported on macOS',
        );
      } else {
        // For all other platforms (Windows, Linux, Web), App Check should NOT be supported
        expect(
          hasAppCheckSupport,
          isFalse,
          reason: 'Firebase App Check should NOT be supported on '
              '${PlatformDetector.platformName}',
        );
      }
    });

    test('Firebase App Check support excludes desktop platforms except macOS', () {
      // Verify that desktop platforms (except macOS) do not support App Check
      
      final hasAppCheckSupport = CapabilityDetector.hasFirebaseAppCheckSupport();
      
      if (PlatformDetector.isDesktop && !PlatformDetector.isMacOS) {
        // Windows and Linux should not support App Check
        expect(
          hasAppCheckSupport,
          isFalse,
          reason: 'Firebase App Check should not be supported on desktop '
              'platforms except macOS. Current platform: ${PlatformDetector.platformName}',
        );
      }
    });

    test('Firebase App Check support includes all mobile platforms', () {
      // Verify that all mobile platforms support App Check
      
      final hasAppCheckSupport = CapabilityDetector.hasFirebaseAppCheckSupport();
      
      if (PlatformDetector.isMobile) {
        // Android and iOS should support App Check
        expect(
          hasAppCheckSupport,
          isTrue,
          reason: 'Firebase App Check should be supported on all mobile platforms. '
              'Current platform: ${PlatformDetector.platformName}',
        );
      }
    });

    test('Firebase App Check support property is boolean', () {
      // Verify that the App Check support detection returns a valid boolean
      
      final hasAppCheckSupport = CapabilityDetector.hasFirebaseAppCheckSupport();
      
      expect(
        hasAppCheckSupport,
        isA<bool>(),
        reason: 'Firebase App Check support should return a boolean value',
      );
    });

    test('Firebase App Check support matches expected platform set', () {
      // Verify the complete set of supported platforms
      
      final hasAppCheckSupport = CapabilityDetector.hasFirebaseAppCheckSupport();
      final platformName = PlatformDetector.platformName;
      
      // Define the set of platforms that should support App Check
      const supportedPlatforms = {'android', 'ios', 'macos'};
      
      final shouldSupport = supportedPlatforms.contains(platformName);
      
      expect(
        hasAppCheckSupport,
        equals(shouldSupport),
        reason: 'Firebase App Check support should match the expected platform set. '
            'Platform: $platformName, '
            'Expected support: $shouldSupport, '
            'Actual support: $hasAppCheckSupport',
      );
    });
  });
}

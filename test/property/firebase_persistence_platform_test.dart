import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/utils/platform_detector.dart';
import 'package:unishare_app/core/utils/capability_detector.dart';

void main() {
  group('Property 7: Firebase Persistence Platform Support', () {
    // Feature: cross-platform-compatibility, Property 7: Firebase Persistence Platform Support
    // **Validates: Requirements 3.2, 3.3**
    test('Firebase RTDB persistence support should be enabled only for Android and iOS', () {
      // This property test verifies that Firebase Realtime Database persistence
      // is enabled if and only if the platform is Android or iOS.
      
      // Get the current platform's persistence support status
      final hasPersistenceSupport = CapabilityDetector.hasFirebasePersistenceSupport();
      
      // Determine if the current platform should support persistence
      final shouldSupportPersistence = PlatformDetector.isAndroid || PlatformDetector.isIOS;
      
      // Verify the property: Persistence support matches expected platform support
      expect(
        hasPersistenceSupport,
        equals(shouldSupportPersistence),
        reason: 'Firebase RTDB persistence should be supported if and only if '
            'the platform is Android or iOS. '
            'Current platform: ${PlatformDetector.platformName}, '
            'Has support: $hasPersistenceSupport, '
            'Should have support: $shouldSupportPersistence',
      );
    });

    test('Firebase persistence support is consistent across multiple calls', () {
      // Verify that the persistence support detection is deterministic
      // and returns consistent results across multiple invocations
      
      for (int i = 0; i < 100; i++) {
        final result1 = CapabilityDetector.hasFirebasePersistenceSupport();
        final result2 = CapabilityDetector.hasFirebasePersistenceSupport();
        
        expect(
          result1,
          equals(result2),
          reason: 'Firebase persistence support detection should be consistent '
              'on iteration $i',
        );
      }
    });

    test('Firebase persistence support aligns with platform detection', () {
      // Verify that persistence support is correctly derived from platform detection
      
      final hasPersistenceSupport = CapabilityDetector.hasFirebasePersistenceSupport();
      
      // If platform is Android or iOS, persistence should be supported
      if (PlatformDetector.isAndroid) {
        expect(
          hasPersistenceSupport,
          isTrue,
          reason: 'Firebase RTDB persistence should be supported on Android',
        );
      } else if (PlatformDetector.isIOS) {
        expect(
          hasPersistenceSupport,
          isTrue,
          reason: 'Firebase RTDB persistence should be supported on iOS',
        );
      } else {
        // For all other platforms (Windows, macOS, Linux, Web), persistence should NOT be supported
        expect(
          hasPersistenceSupport,
          isFalse,
          reason: 'Firebase RTDB persistence should NOT be supported on '
              '${PlatformDetector.platformName}',
        );
      }
    });

    test('Firebase persistence support excludes all desktop platforms', () {
      // Verify that desktop platforms do not support persistence
      
      final hasPersistenceSupport = CapabilityDetector.hasFirebasePersistenceSupport();
      
      if (PlatformDetector.isDesktop) {
        // Windows, macOS, and Linux should not support persistence
        expect(
          hasPersistenceSupport,
          isFalse,
          reason: 'Firebase RTDB persistence should not be supported on desktop '
              'platforms. Current platform: ${PlatformDetector.platformName}',
        );
      }
    });

    test('Firebase persistence support includes all mobile platforms', () {
      // Verify that all mobile platforms support persistence
      
      final hasPersistenceSupport = CapabilityDetector.hasFirebasePersistenceSupport();
      
      if (PlatformDetector.isMobile) {
        // Android and iOS should support persistence
        expect(
          hasPersistenceSupport,
          isTrue,
          reason: 'Firebase RTDB persistence should be supported on all mobile platforms. '
              'Current platform: ${PlatformDetector.platformName}',
        );
      }
    });

    test('Firebase persistence support property is boolean', () {
      // Verify that the persistence support detection returns a valid boolean
      
      final hasPersistenceSupport = CapabilityDetector.hasFirebasePersistenceSupport();
      
      expect(
        hasPersistenceSupport,
        isA<bool>(),
        reason: 'Firebase persistence support should return a boolean value',
      );
    });

    test('Firebase persistence support matches expected platform set', () {
      // Verify the complete set of supported platforms
      
      final hasPersistenceSupport = CapabilityDetector.hasFirebasePersistenceSupport();
      final platformName = PlatformDetector.platformName;
      
      // Define the set of platforms that should support persistence
      const supportedPlatforms = {'android', 'ios'};
      
      final shouldSupport = supportedPlatforms.contains(platformName);
      
      expect(
        hasPersistenceSupport,
        equals(shouldSupport),
        reason: 'Firebase RTDB persistence support should match the expected platform set. '
            'Platform: $platformName, '
            'Expected support: $shouldSupport, '
            'Actual support: $hasPersistenceSupport',
      );
    });

    test('Firebase persistence support is a subset of mobile platforms', () {
      // Verify that persistence support implies mobile platform
      
      final hasPersistenceSupport = CapabilityDetector.hasFirebasePersistenceSupport();
      final isMobile = PlatformDetector.isMobile;
      
      // If persistence is supported, the platform must be mobile
      if (hasPersistenceSupport) {
        expect(
          isMobile,
          isTrue,
          reason: 'If Firebase RTDB persistence is supported, the platform must be mobile. '
              'Current platform: ${PlatformDetector.platformName}',
        );
      }
    });

    test('Firebase persistence support excludes web platform', () {
      // Verify that web platform does not support persistence
      
      final hasPersistenceSupport = CapabilityDetector.hasFirebasePersistenceSupport();
      
      if (PlatformDetector.isWeb) {
        expect(
          hasPersistenceSupport,
          isFalse,
          reason: 'Firebase RTDB persistence should not be supported on web platform',
        );
      }
    });

    test('Firebase persistence support is mutually exclusive with Windows', () {
      // Verify that Windows specifically does not support persistence
      
      final hasPersistenceSupport = CapabilityDetector.hasFirebasePersistenceSupport();
      
      if (PlatformDetector.isWindows) {
        expect(
          hasPersistenceSupport,
          isFalse,
          reason: 'Firebase RTDB persistence should not be supported on Windows',
        );
      }
    });

    test('Firebase persistence support matches mobile platform definition', () {
      // Verify that persistence support exactly matches the mobile platform definition
      
      final hasPersistenceSupport = CapabilityDetector.hasFirebasePersistenceSupport();
      final isMobile = PlatformDetector.isMobile;
      
      // Persistence support should be equivalent to mobile platform
      expect(
        hasPersistenceSupport,
        equals(isMobile),
        reason: 'Firebase RTDB persistence support should be equivalent to mobile platform. '
            'Current platform: ${PlatformDetector.platformName}, '
            'Is mobile: $isMobile, '
            'Has persistence support: $hasPersistenceSupport',
      );
    });
  });
}

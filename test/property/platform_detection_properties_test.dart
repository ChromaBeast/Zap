import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/utils/platform_detector.dart';
import 'package:unishare_app/core/utils/capability_detector.dart';

void main() {
  group('Property 24: Universal Build Success', () {
    // Feature: cross-platform-compatibility, Property 24: Universal Build Success
    // **Validates: Requirements 12.1**
    test('platform detection classes should be instantiable and callable', () {
      // This property test verifies that the platform detection infrastructure
      // can be successfully built and used across all platforms.
      
      // Verify PlatformDetector methods are accessible
      expect(PlatformDetector.currentPlatform, isNotNull);
      expect(PlatformDetector.isAndroid, isA<bool>());
      expect(PlatformDetector.isIOS, isA<bool>());
      expect(PlatformDetector.isWindows, isA<bool>());
      expect(PlatformDetector.isMacOS, isA<bool>());
      expect(PlatformDetector.isLinux, isA<bool>());
      expect(PlatformDetector.isWeb, isA<bool>());
      expect(PlatformDetector.isMobile, isA<bool>());
      expect(PlatformDetector.isDesktop, isA<bool>());
      expect(PlatformDetector.platformName, isA<String>());
      
      // Verify CapabilityDetector methods are accessible
      expect(CapabilityDetector.hasCameraSupport(), isA<bool>());
      expect(CapabilityDetector.hasNotificationSupport(), isA<bool>());
      expect(CapabilityDetector.hasBackgroundServiceSupport(), isA<bool>());
      expect(CapabilityDetector.hasFirebaseAppCheckSupport(), isA<bool>());
      expect(CapabilityDetector.hasFirebasePersistenceSupport(), isA<bool>());
      expect(CapabilityDetector.hasFirebaseMessagingSupport(), isA<bool>());
      expect(CapabilityDetector.requiresRuntimePermissions(), isA<bool>());
      expect(CapabilityDetector.hasQRGenerationSupport(), isA<bool>());
      expect(CapabilityDetector.hasFilePickerSupport(), isA<bool>());
      expect(CapabilityDetector.hasShareHandlerSupport(), isA<bool>());
      expect(CapabilityDetector.hasWebRTCSupport(), isA<bool>());
      expect(CapabilityDetector.hasDatabaseSupport(), isA<bool>());
    });

    test('platform detection should be consistent across multiple calls', () {
      // Verify that platform detection returns consistent results
      for (int i = 0; i < 100; i++) {
        final platform1 = PlatformDetector.platformName;
        final platform2 = PlatformDetector.platformName;
        expect(platform1, equals(platform2),
            reason: 'Platform name should be consistent on iteration $i');
        
        final isMobile1 = PlatformDetector.isMobile;
        final isMobile2 = PlatformDetector.isMobile;
        expect(isMobile1, equals(isMobile2),
            reason: 'isMobile should be consistent on iteration $i');
        
        final isDesktop1 = PlatformDetector.isDesktop;
        final isDesktop2 = PlatformDetector.isDesktop;
        expect(isDesktop1, equals(isDesktop2),
            reason: 'isDesktop should be consistent on iteration $i');
      }
    });

    test('capability detection should be consistent across multiple calls', () {
      // Verify that capability detection returns consistent results
      for (int i = 0; i < 100; i++) {
        final camera1 = CapabilityDetector.hasCameraSupport();
        final camera2 = CapabilityDetector.hasCameraSupport();
        expect(camera1, equals(camera2),
            reason: 'Camera support should be consistent on iteration $i');
        
        final notification1 = CapabilityDetector.hasNotificationSupport();
        final notification2 = CapabilityDetector.hasNotificationSupport();
        expect(notification1, equals(notification2),
            reason: 'Notification support should be consistent on iteration $i');
        
        final appCheck1 = CapabilityDetector.hasFirebaseAppCheckSupport();
        final appCheck2 = CapabilityDetector.hasFirebaseAppCheckSupport();
        expect(appCheck1, equals(appCheck2),
            reason: 'Firebase App Check support should be consistent on iteration $i');
      }
    });

    test('exactly one platform should be detected as current', () {
      // Verify that exactly one platform is detected (excluding web)
      final platformFlags = [
        PlatformDetector.isAndroid,
        PlatformDetector.isIOS,
        PlatformDetector.isWindows,
        PlatformDetector.isMacOS,
        PlatformDetector.isLinux,
      ];
      
      if (!PlatformDetector.isWeb) {
        final trueCount = platformFlags.where((flag) => flag).length;
        expect(trueCount, equals(1),
            reason: 'Exactly one platform should be detected as true');
      }
    });

    test('mobile and desktop should be mutually exclusive', () {
      // Verify that a platform cannot be both mobile and desktop
      final isMobile = PlatformDetector.isMobile;
      final isDesktop = PlatformDetector.isDesktop;
      
      if (!PlatformDetector.isWeb) {
        expect(isMobile && isDesktop, isFalse,
            reason: 'Platform cannot be both mobile and desktop');
        expect(isMobile || isDesktop, isTrue,
            reason: 'Platform must be either mobile or desktop');
      }
    });

    test('capability detection aligns with platform detection', () {
      // Verify that capabilities align with platform characteristics
      final isMobile = PlatformDetector.isMobile;
      
      // Camera support should match mobile platforms
      expect(CapabilityDetector.hasCameraSupport(), equals(isMobile),
          reason: 'Camera support should match mobile platforms');
      
      // Notification support should match mobile platforms
      expect(CapabilityDetector.hasNotificationSupport(), equals(isMobile),
          reason: 'Notification support should match mobile platforms');
      
      // Background service support should match mobile platforms
      expect(CapabilityDetector.hasBackgroundServiceSupport(), equals(isMobile),
          reason: 'Background service support should match mobile platforms');
      
      // Firebase Messaging support should match mobile platforms
      expect(CapabilityDetector.hasFirebaseMessagingSupport(), equals(isMobile),
          reason: 'Firebase Messaging support should match mobile platforms');
      
      // Runtime permissions should match mobile platforms
      expect(CapabilityDetector.requiresRuntimePermissions(), equals(isMobile),
          reason: 'Runtime permissions should match mobile platforms');
      
      // Share handler support should match mobile platforms
      expect(CapabilityDetector.hasShareHandlerSupport(), equals(isMobile),
          reason: 'Share handler support should match mobile platforms');
    });

    test('firebase app check support includes mobile and macOS', () {
      // Verify Firebase App Check support logic
      final hasAppCheck = CapabilityDetector.hasFirebaseAppCheckSupport();
      final shouldHaveAppCheck = PlatformDetector.isAndroid ||
          PlatformDetector.isIOS ||
          PlatformDetector.isMacOS;
      
      expect(hasAppCheck, equals(shouldHaveAppCheck),
          reason: 'Firebase App Check should be supported on Android, iOS, and macOS');
    });

    test('firebase persistence support is mobile-only', () {
      // Verify Firebase persistence support logic
      final hasPersistence = CapabilityDetector.hasFirebasePersistenceSupport();
      final shouldHavePersistence = PlatformDetector.isAndroid || PlatformDetector.isIOS;
      
      expect(hasPersistence, equals(shouldHavePersistence),
          reason: 'Firebase persistence should be supported on Android and iOS only');
    });

    test('universal capabilities are always true', () {
      // Verify that universal capabilities are always available
      expect(CapabilityDetector.hasQRGenerationSupport(), isTrue,
          reason: 'QR generation should be supported on all platforms');
      expect(CapabilityDetector.hasFilePickerSupport(), isTrue,
          reason: 'File picker should be supported on all platforms');
      expect(CapabilityDetector.hasWebRTCSupport(), isTrue,
          reason: 'WebRTC should be supported on all platforms');
      expect(CapabilityDetector.hasDatabaseSupport(), isTrue,
          reason: 'Database should be supported on all platforms');
    });

    test('platform name matches detected platform', () {
      // Verify that platform name string matches the detected platform
      final platformName = PlatformDetector.platformName;
      
      if (PlatformDetector.isAndroid) {
        expect(platformName, equals('android'));
      } else if (PlatformDetector.isIOS) {
        expect(platformName, equals('ios'));
      } else if (PlatformDetector.isWindows) {
        expect(platformName, equals('windows'));
      } else if (PlatformDetector.isMacOS) {
        expect(platformName, equals('macos'));
      } else if (PlatformDetector.isLinux) {
        expect(platformName, equals('linux'));
      } else if (PlatformDetector.isWeb) {
        expect(platformName, equals('web'));
      }
      
      expect(platformName, isNotEmpty,
          reason: 'Platform name should not be empty');
    });
  });
}

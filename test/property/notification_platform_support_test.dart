import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/utils/platform_detector.dart';
import 'package:unishare_app/core/utils/capability_detector.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('Property 13: Notification Platform Support', () {
    // Feature: cross-platform-compatibility, Property 13: Notification Platform Support
    // **Validates: Requirements 6.1, 6.2, 6.3**

    test('Local notifications should be supported only on Android and iOS', () {
      // This property test verifies that local notification support
      // is available if and only if the platform is Android or iOS.

      final hasNotificationSupport = CapabilityDetector.hasNotificationSupport();
      final shouldHaveNotifications = PlatformDetector.isAndroid || PlatformDetector.isIOS;

      expect(
        hasNotificationSupport,
        equals(shouldHaveNotifications),
        reason: 'Local notifications should be supported if and only if '
            'the platform is Android or iOS. '
            'Current platform: ${PlatformDetector.platformName}, '
            'Has notification support: $hasNotificationSupport, '
            'Should have notifications: $shouldHaveNotifications',
      );
    });

    test('Firebase Cloud Messaging should be supported only on Android and iOS', () {
      // This property test verifies that FCM support
      // is available if and only if the platform is Android or iOS.

      final hasFCMSupport = CapabilityDetector.hasFirebaseMessagingSupport();
      final shouldHaveFCM = PlatformDetector.isAndroid || PlatformDetector.isIOS;

      expect(
        hasFCMSupport,
        equals(shouldHaveFCM),
        reason: 'Firebase Cloud Messaging should be supported if and only if '
            'the platform is Android or iOS. '
            'Current platform: ${PlatformDetector.platformName}, '
            'Has FCM support: $hasFCMSupport, '
            'Should have FCM: $shouldHaveFCM',
      );
    });

    test('Windows platform should not have notification support', () {
      // This property test verifies Windows-specific notification behavior

      if (PlatformDetector.isWindows) {
        final hasNotificationSupport = CapabilityDetector.hasNotificationSupport();
        final hasFCMSupport = CapabilityDetector.hasFirebaseMessagingSupport();

        expect(
          hasNotificationSupport,
          isFalse,
          reason: 'Windows should not support local notifications',
        );

        expect(
          hasFCMSupport,
          isFalse,
          reason: 'Windows should not support Firebase Cloud Messaging',
        );
      }
    });

    test('Mobile platforms should have full notification support', () {
      // This property test verifies mobile platform notification capabilities

      if (PlatformDetector.isMobile) {
        final hasNotificationSupport = CapabilityDetector.hasNotificationSupport();
        final hasFCMSupport = CapabilityDetector.hasFirebaseMessagingSupport();

        expect(
          hasNotificationSupport,
          isTrue,
          reason: 'Mobile platforms should support local notifications. '
              'Current platform: ${PlatformDetector.platformName}',
        );

        expect(
          hasFCMSupport,
          isTrue,
          reason: 'Mobile platforms should support Firebase Cloud Messaging. '
              'Current platform: ${PlatformDetector.platformName}',
        );
      }
    });

    test('Desktop platforms should not have notification support', () {
      // This property test verifies desktop platform notification behavior

      if (PlatformDetector.isDesktop) {
        final hasNotificationSupport = CapabilityDetector.hasNotificationSupport();
        final hasFCMSupport = CapabilityDetector.hasFirebaseMessagingSupport();

        expect(
          hasNotificationSupport,
          isFalse,
          reason: 'Desktop platforms should not support local notifications. '
              'Current platform: ${PlatformDetector.platformName}',
        );

        expect(
          hasFCMSupport,
          isFalse,
          reason: 'Desktop platforms should not support Firebase Cloud Messaging. '
              'Current platform: ${PlatformDetector.platformName}',
        );
      }
    });

    test('Notification capabilities are consistent across multiple calls', () {
      // Verify that capability detection is deterministic

      for (int i = 0; i < 100; i++) {
        final notif1 = CapabilityDetector.hasNotificationSupport();
        final notif2 = CapabilityDetector.hasNotificationSupport();
        final fcm1 = CapabilityDetector.hasFirebaseMessagingSupport();
        final fcm2 = CapabilityDetector.hasFirebaseMessagingSupport();

        expect(
          notif1,
          equals(notif2),
          reason: 'Notification support detection should be consistent on iteration $i',
        );

        expect(
          fcm1,
          equals(fcm2),
          reason: 'FCM support detection should be consistent on iteration $i',
        );
      }
    });

    test('Notification capabilities align with platform detection', () {
      // Verify that notification capabilities are correctly derived from platform detection

      final hasNotificationSupport = CapabilityDetector.hasNotificationSupport();
      final hasFCMSupport = CapabilityDetector.hasFirebaseMessagingSupport();

      if (PlatformDetector.isAndroid) {
        expect(
          hasNotificationSupport,
          isTrue,
          reason: 'Android should support local notifications',
        );
        expect(
          hasFCMSupport,
          isTrue,
          reason: 'Android should support Firebase Cloud Messaging',
        );
      } else if (PlatformDetector.isIOS) {
        expect(
          hasNotificationSupport,
          isTrue,
          reason: 'iOS should support local notifications',
        );
        expect(
          hasFCMSupport,
          isTrue,
          reason: 'iOS should support Firebase Cloud Messaging',
        );
      } else if (PlatformDetector.isWindows) {
        expect(
          hasNotificationSupport,
          isFalse,
          reason: 'Windows should not support local notifications',
        );
        expect(
          hasFCMSupport,
          isFalse,
          reason: 'Windows should not support Firebase Cloud Messaging',
        );
      } else {
        // For other desktop platforms (Linux, macOS), verify they follow desktop pattern
        if (PlatformDetector.isDesktop) {
          expect(
            hasNotificationSupport,
            isFalse,
            reason: 'Desktop platforms should not support local notifications',
          );
          expect(
            hasFCMSupport,
            isFalse,
            reason: 'Desktop platforms should not support Firebase Cloud Messaging',
          );
        }
      }
    });

    test('Notification capability properties return boolean values', () {
      // Verify that capability detection returns valid boolean values

      final hasNotificationSupport = CapabilityDetector.hasNotificationSupport();
      final hasFCMSupport = CapabilityDetector.hasFirebaseMessagingSupport();

      expect(
        hasNotificationSupport,
        isA<bool>(),
        reason: 'Notification support should return a boolean value',
      );

      expect(
        hasFCMSupport,
        isA<bool>(),
        reason: 'FCM support should return a boolean value',
      );
    });

    test('Notification support matches mobile platform detection', () {
      // Verify that notification support exactly matches mobile platform status

      final hasNotificationSupport = CapabilityDetector.hasNotificationSupport();
      final hasFCMSupport = CapabilityDetector.hasFirebaseMessagingSupport();
      final isMobile = PlatformDetector.isMobile;

      expect(
        hasNotificationSupport,
        equals(isMobile),
        reason: 'Notification support should exactly match mobile platform status. '
            'Platform: ${PlatformDetector.platformName}, '
            'Is mobile: $isMobile, '
            'Has notification support: $hasNotificationSupport',
      );

      expect(
        hasFCMSupport,
        equals(isMobile),
        reason: 'FCM support should exactly match mobile platform status. '
            'Platform: ${PlatformDetector.platformName}, '
            'Is mobile: $isMobile, '
            'Has FCM support: $hasFCMSupport',
      );
    });

    test('FCM support implies notification support', () {
      // Verify that FCM support is a subset of notification support

      final hasNotificationSupport = CapabilityDetector.hasNotificationSupport();
      final hasFCMSupport = CapabilityDetector.hasFirebaseMessagingSupport();

      if (hasFCMSupport) {
        expect(
          hasNotificationSupport,
          isTrue,
          reason: 'If FCM is supported, local notifications must also be supported. '
              'Platform: ${PlatformDetector.platformName}',
        );
      }
    });

    test('Notification support is platform-dependent', () {
      // Verify that notification support varies by platform type

      final hasNotificationSupport = CapabilityDetector.hasNotificationSupport();

      // Should be true for mobile
      if (PlatformDetector.isMobile) {
        expect(
          hasNotificationSupport,
          isTrue,
          reason: 'Mobile platforms should support notifications',
        );
      }

      // Should be false for desktop
      if (PlatformDetector.isDesktop) {
        expect(
          hasNotificationSupport,
          isFalse,
          reason: 'Desktop platforms should not support notifications',
        );
      }
    });
  });
}

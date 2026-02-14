import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/services/permission_manager.dart';
import 'package:unishare_app/core/utils/platform_detector.dart';
import 'package:unishare_app/core/utils/capability_detector.dart';

void main() {
  group('PermissionManager', () {
    late PermissionManager permissionManager;

    setUp(() {
      permissionManager = PermissionManager();
    });

    test('should be instantiable', () {
      expect(permissionManager, isNotNull);
      expect(permissionManager, isA<PermissionManager>());
    });

    test('should have camera permission request method', () {
      expect(permissionManager.requestCameraPermission, isA<Function>());
    });

    test('should have storage permission request method', () {
      expect(permissionManager.requestStoragePermission, isA<Function>());
    });

    test('should have notification permission request method', () {
      expect(permissionManager.requestNotificationPermission, isA<Function>());
    });

    test('should have camera permission status check method', () {
      expect(permissionManager.isCameraPermissionGranted, isA<Function>());
    });

    test('should have storage permission status check method', () {
      expect(permissionManager.isStoragePermissionGranted, isA<Function>());
    });

    test('should have notification permission status check method', () {
      expect(permissionManager.isNotificationPermissionGranted, isA<Function>());
    });

    test('camera permission should respect platform capabilities', () async {
      // On platforms without camera support, camera permission should return false
      if (!CapabilityDetector.hasCameraSupport()) {
        final result = await permissionManager.isCameraPermissionGranted();
        expect(result, isFalse);
      }
    });

    test('storage permission should handle platform differences', () async {
      // Storage permissions should be handled differently on Android vs iOS vs other platforms
      // On non-mobile platforms, storage permission should return true (not applicable)
      if (!PlatformDetector.isMobile) {
        final result = await permissionManager.isStoragePermissionGranted();
        expect(result, isTrue);
      }
    });

    test('notification permission should respect platform capabilities', () async {
      // On platforms without notification support, notification permission should return true (not applicable)
      if (!CapabilityDetector.hasNotificationSupport()) {
        final result = await permissionManager.isNotificationPermissionGranted();
        expect(result, isTrue);
      }
    });
  });
}

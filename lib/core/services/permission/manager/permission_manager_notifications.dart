part of 'permission_manager.dart';

extension PermissionManagerNotifications on PermissionManager {
  /// Requests notification permission on Android 13+ and iOS.
  ///
  /// Skips the request on platforms where notifications are not supported
  /// or where the permission is not required.
  ///
  /// Requirements: 7.3, 7.4, 7.5
  Future<bool> requestNotificationPermission() async {
    // Skip if notifications are not supported on this platform
    if (!CapabilityDetector.hasNotificationSupport()) {
      return true; // Not applicable, return true to indicate no blocking issue
    }

    // Check if we need to request notification permission
    if (PlatformDetector.isAndroid) {
      // Only request on Android 13+ (API 33+)
      final androidInfo = await _deviceInfo.androidInfo;
      if (androidInfo.version.sdkInt < 33) {
        return true; // Not required on Android < 13
      }
    }

    try {
      final status = await Permission.notification.request();

      if (status.isGranted) {
        return true;
      } else if (status.isDenied) {
        _showPermissionDeniedGuidance(
          'Notifications',
          'Notification access allows you to receive updates about file transfers. '
              'You can still use the app, but you won\'t receive transfer notifications.',
        );
        return false;
      } else if (status.isPermanentlyDenied) {
        _showPermanentlyDeniedGuidance(
          'Notifications',
          'Notification access is permanently denied. To enable notifications, '
              'please go to Settings and grant notification permission.',
        );
        return false;
      }

      return false;
    } catch (e) {
      _handlePermissionError('Notifications', e);
      return false;
    }
  }

  /// Checks if notification permission is currently granted.
  Future<bool> isNotificationPermissionGranted() async {
    if (!CapabilityDetector.hasNotificationSupport()) {
      return true; // Not applicable
    }

    if (PlatformDetector.isAndroid) {
      final androidInfo = await _deviceInfo.androidInfo;
      if (androidInfo.version.sdkInt < 33) {
        return true; // Not required on Android < 13
      }
    }

    final status = await Permission.notification.status;
    return status.isGranted;
  }
}

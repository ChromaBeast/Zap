import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:permission_handler/permission_handler.dart';

enum NotificationPermissionState {
  notRequired,
  granted,
  denied,
  permanentlyDenied,
}

class PermissionService extends AppResource {
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  /// FilePicker uses the system picker, so broad storage access is not needed.
  Future<bool> requestStoragePermissions() async {
    return true;
  }

  /// System file pickers grant access to user-selected files without a broad permission.
  Future<bool> isStoragePermissionGranted() async {
    return true;
  }

  /// Checks if camera permission is granted.
  Future<bool> isCameraPermissionGranted() async {
    if (AppPlatform.isWeb) return true;
    if (!Platform.isAndroid && !Platform.isIOS) return true;
    final status = await Permission.camera.status;
    return status.isGranted;
  }

  /// Requests camera permission for QR scanning.
  Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  Future<bool> requestLocationPermission() async {
    if (AppPlatform.isWeb) return true;
    if (!Platform.isAndroid && !Platform.isIOS) {
      return true;
    }
    final status = await Permission.locationWhenInUse.request();
    return status.isGranted;
  }

  /// Requests notification permission.
  Future<bool> requestNotificationPermission() async {
    final currentState = await getNotificationPermissionState();
    if (currentState == NotificationPermissionState.notRequired ||
        currentState == NotificationPermissionState.granted) {
      return true;
    }

    final status = await Permission.notification.request();
    return status.isGranted;
  }

  Future<NotificationPermissionState> getNotificationPermissionState() async {
    if (!await _requiresNotificationPermission()) {
      return NotificationPermissionState.notRequired;
    }

    final status = await Permission.notification.status;
    if (status.isGranted) {
      return NotificationPermissionState.granted;
    }
    if (status.isPermanentlyDenied) {
      return NotificationPermissionState.permanentlyDenied;
    }
    return NotificationPermissionState.denied;
  }

  Future<bool> isNotificationPermissionGranted() async {
    final state = await getNotificationPermissionState();
    return state == NotificationPermissionState.notRequired ||
        state == NotificationPermissionState.granted;
  }

  Future<bool> isLocationPermissionGranted() async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return true;
    }
    final status = await Permission.locationWhenInUse.status;
    return status.isGranted;
  }

  Future<bool> openSystemSettings() async => openAppSettings();

  Future<bool> _requiresNotificationPermission() async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return false;
    }

    if (Platform.isAndroid) {
      final androidInfo = await _deviceInfo.androidInfo;
      return androidInfo.version.sdkInt >= 33;
    }

    return true;
  }
}

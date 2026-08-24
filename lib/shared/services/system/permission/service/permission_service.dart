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

  /// Requests storage permissions based on Android version.
  Future<bool> requestStoragePermissions() async {
    // dart:io Platform throws under dart2js; nothing to request on web.
    if (AppPlatform.isWeb) return true;
    if (Platform.isAndroid) {
      final androidInfo = await _deviceInfo.androidInfo;
      if (androidInfo.version.sdkInt >= 33) {
        // Android 13+
        final photos = await Permission.photos.request();
        final videos = await Permission.videos.request();
        final audio = await Permission.audio.request();

        // We consider it "granted" if we have at least partial access,
        // or if the user granted the specific ones we need.
        // For simplicity, checking if photos or videos are granted.
        return photos.isGranted || videos.isGranted || audio.isGranted;
      } else {
        // Android < 13
        final status = await Permission.storage.request();
        return status.isGranted;
      }
    } else if (Platform.isIOS) {
      // iOS handling
      final status = await Permission.photos.request();
      return status.isGranted || await Permission.storage.isGranted;
    }
    return true; // Web/Desktop assume true or handle differently
  }

  /// Checks if storage/photo permissions are granted.
  Future<bool> isStoragePermissionGranted() async {
    if (AppPlatform.isWeb) return true;
    if (!Platform.isAndroid && !Platform.isIOS) return true;
    final photos = await Permission.photos.status;
    final storage = await Permission.storage.status;
    final videos = await Permission.videos.status;
    final audio = await Permission.audio.status;
    return photos.isGranted || storage.isGranted || videos.isGranted || audio.isGranted;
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


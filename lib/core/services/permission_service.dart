import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionService extends GetxService {
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  /// Requests storage permissions based on Android version.
  Future<bool> requestStoragePermissions() async {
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

  /// Requests camera permission for QR scanning.
  Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  /// Requests notification permission.
  Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }
}

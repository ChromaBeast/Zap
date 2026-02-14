import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import '../utils/capability_detector.dart';
import '../utils/platform_detector.dart';

/// Permission Manager handles runtime permission requests appropriately
/// for each platform with graceful handling of denials and platform-specific
/// API level considerations.
///
/// Requirements: 4.4, 7.1, 7.2, 7.3, 7.4, 7.5
class PermissionManager extends GetxService {
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  /// Requests camera permission for QR scanning on mobile platforms.
  /// 
  /// Returns false if camera is not supported on the platform.
  /// Handles permission denial gracefully with user guidance.
  /// 
  /// Requirements: 4.4, 7.1, 7.4, 7.5
  Future<bool> requestCameraPermission() async {
    // Skip if camera is not supported on this platform
    if (!CapabilityDetector.hasCameraSupport()) {
      return false;
    }

    try {
      final status = await Permission.camera.request();
      
      if (status.isGranted) {
        return true;
      } else if (status.isDenied) {
        _showPermissionDeniedGuidance(
          'Camera',
          'Camera access is needed to scan QR codes for quick device pairing. '
          'You can still connect manually using a pairing code.',
        );
        return false;
      } else if (status.isPermanentlyDenied) {
        _showPermanentlyDeniedGuidance(
          'Camera',
          'Camera access is permanently denied. To enable QR scanning, '
          'please go to Settings and grant camera permission.',
        );
        return false;
      }
      
      return false;
    } catch (e) {
      _handlePermissionError('Camera', e);
      return false;
    }
  }

  /// Requests storage permissions on Android based on API level.
  /// 
  /// - API 33+: Requests READ_MEDIA_IMAGES, READ_MEDIA_VIDEO, READ_MEDIA_AUDIO
  /// - API < 33: Requests READ_EXTERNAL_STORAGE
  /// - iOS: Requests photos permission
  /// - Other platforms: Returns true (not applicable)
  /// 
  /// Requirements: 7.2, 7.4, 7.5
  Future<bool> requestStoragePermission() async {
    if (PlatformDetector.isAndroid) {
      return await _requestAndroidStoragePermission();
    } else if (PlatformDetector.isIOS) {
      return await _requestIOSStoragePermission();
    }
    
    // Storage permissions not applicable on other platforms
    return true;
  }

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

  /// Requests Android storage permissions based on API level.
  /// 
  /// Requirements: 7.2, 7.4
  Future<bool> _requestAndroidStoragePermission() async {
    try {
      final androidInfo = await _deviceInfo.androidInfo;
      
      if (androidInfo.version.sdkInt >= 33) {
        // Android 13+ (API 33+): Use granular media permissions
        final photos = await Permission.photos.request();
        final videos = await Permission.videos.request();
        final audio = await Permission.audio.request();
        
        // Consider granted if at least one media type is granted
        final isGranted = photos.isGranted || videos.isGranted || audio.isGranted;
        
        if (!isGranted) {
          final isPermanentlyDenied = photos.isPermanentlyDenied || 
                                     videos.isPermanentlyDenied || 
                                     audio.isPermanentlyDenied;
          
          if (isPermanentlyDenied) {
            _showPermanentlyDeniedGuidance(
              'Storage',
              'Media access is permanently denied. To share files, '
              'please go to Settings and grant media permissions.',
            );
          } else {
            _showPermissionDeniedGuidance(
              'Storage',
              'Media access is needed to select and share files. '
              'Without this permission, you won\'t be able to share files.',
            );
          }
        }
        
        return isGranted;
      } else {
        // Android < 13: Use READ_EXTERNAL_STORAGE
        final status = await Permission.storage.request();
        
        if (status.isGranted) {
          return true;
        } else if (status.isPermanentlyDenied) {
          _showPermanentlyDeniedGuidance(
            'Storage',
            'Storage access is permanently denied. To share files, '
            'please go to Settings and grant storage permission.',
          );
        } else {
          _showPermissionDeniedGuidance(
            'Storage',
            'Storage access is needed to select and share files. '
            'Without this permission, you won\'t be able to share files.',
          );
        }
        
        return false;
      }
    } catch (e) {
      _handlePermissionError('Storage', e);
      return false;
    }
  }

  /// Requests iOS storage permissions.
  /// 
  /// Requirements: 7.4
  Future<bool> _requestIOSStoragePermission() async {
    try {
      final status = await Permission.photos.request();
      
      if (status.isGranted) {
        return true;
      } else if (status.isPermanentlyDenied) {
        _showPermanentlyDeniedGuidance(
          'Photos',
          'Photos access is permanently denied. To share files, '
          'please go to Settings and grant photos permission.',
        );
      } else {
        _showPermissionDeniedGuidance(
          'Photos',
          'Photos access is needed to select and share files. '
          'Without this permission, you won\'t be able to share files.',
        );
      }
      
      return false;
    } catch (e) {
      _handlePermissionError('Photos', e);
      return false;
    }
  }

  /// Shows user guidance when a permission is denied.
  /// 
  /// Requirements: 7.4
  void _showPermissionDeniedGuidance(String permissionName, String message) {
    Get.snackbar(
      '$permissionName Permission Denied',
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 5),
    );
  }

  /// Shows user guidance when a permission is permanently denied
  /// and provides option to open app settings.
  /// 
  /// Requirements: 7.4
  void _showPermanentlyDeniedGuidance(String permissionName, String message) {
    Get.snackbar(
      '$permissionName Permission Required',
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 7),
      mainButton: TextButton(
        onPressed: () {
          openAppSettings();
        },
        child: const Text('Open Settings'),
      ),
    );
  }

  /// Handles errors that occur during permission requests.
  /// 
  /// Requirements: 7.4
  void _handlePermissionError(String permissionName, Object error) {
    Get.snackbar(
      'Permission Error',
      'An error occurred while requesting $permissionName permission. '
      'Please try again or check your device settings.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 5),
    );
    
    // Log the error for debugging
    debugPrint('PermissionManager: Error requesting $permissionName permission: $error');
  }

  /// Checks if camera permission is currently granted.
  /// Returns false if camera is not supported on the platform.
  Future<bool> isCameraPermissionGranted() async {
    if (!CapabilityDetector.hasCameraSupport()) {
      return false;
    }
    final status = await Permission.camera.status;
    return status.isGranted;
  }

  /// Checks if storage permission is currently granted.
  Future<bool> isStoragePermissionGranted() async {
    if (PlatformDetector.isAndroid) {
      final androidInfo = await _deviceInfo.androidInfo;
      if (androidInfo.version.sdkInt >= 33) {
        final photos = await Permission.photos.status;
        final videos = await Permission.videos.status;
        final audio = await Permission.audio.status;
        return photos.isGranted || videos.isGranted || audio.isGranted;
      } else {
        final status = await Permission.storage.status;
        return status.isGranted;
      }
    } else if (PlatformDetector.isIOS) {
      final status = await Permission.photos.status;
      return status.isGranted;
    }
    return true; // Not applicable on other platforms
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

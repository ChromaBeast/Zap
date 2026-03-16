part of 'permission_manager.dart';

extension PermissionManagerStorage on PermissionManager {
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
        final isGranted =
            photos.isGranted || videos.isGranted || audio.isGranted;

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
}

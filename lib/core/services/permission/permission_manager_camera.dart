part of 'permission_manager.dart';

extension PermissionManagerCamera on PermissionManager {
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

  /// Checks if camera permission is currently granted.
  /// Returns false if camera is not supported on the platform.
  Future<bool> isCameraPermissionGranted() async {
    if (!CapabilityDetector.hasCameraSupport()) {
      return false;
    }
    final status = await Permission.camera.status;
    return status.isGranted;
  }
}

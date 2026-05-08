part of '../qr_module_manager.dart';

enum _CameraRecoveryAction {
  openSettings,
  manual,
}

extension QRModuleManagerUI on QRModuleManager {
  /// Generates a QR code widget for the given data.
  ///
  /// This method is available on all platforms.
  ///
  /// [data] The data to encode in the QR code
  /// [size] The size of the QR code widget (default: 250.0)
  Widget generateQRCode(String data, {double size = 250.0}) {
    return QrImageView(
      data: data,
      version: QrVersions.auto,
      size: size,
      backgroundColor: Colors.white,
    );
  }

  Future<String?> enterManualConnectionCode() {
    return _showAlternativeConnectionMethod();
  }

  /// Shows an alternative connection method dialog for platforms
  /// without camera support.
  ///
  /// Allows users to manually enter a connection code or device ID.
  ///
  /// Returns the entered connection data, or null if cancelled.
  Future<String?> _showAlternativeConnectionMethod() async {
    final TextEditingController controller = TextEditingController();
    String? result;

    await AppResources.dialog(
      AppConfirmDialog(
        titleText: 'Manual Connection',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'QR scanning is not available on this platform. '
              'Please enter the connection code manually:',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Connection Code',
                hintText: 'AppResources://connect?id=...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        secondaryLabel: 'Cancel',
        onSecondary: () => AppResources.back(),
        primaryLabel: 'Connect',
        onPrimary: () {
          result = controller.text.trim();
          AppResources.back();
        },
      ),
    );

    controller.dispose();
    return result;
  }

  Future<String?> _recoverCameraAccess(PermissionStatus status) async {
    final action = await AppResources.dialog<_CameraRecoveryAction>(
      AppConfirmDialog(
        titleText: 'Camera permission needed',
        contentText: status.isPermanentlyDenied || status.isRestricted
            ? 'Camera access is blocked in system settings. Open Settings to enable it, or enter the connection code manually.'
            : 'Camera access is needed to scan QR codes. Open Settings to enable it, or enter the connection code manually.',
        primaryLabel: 'Open Settings',
        onPrimary: () => AppResources.back(result: _CameraRecoveryAction.openSettings),
        secondaryLabel: 'Enter Manually',
        onSecondary: () => AppResources.back(result: _CameraRecoveryAction.manual),
      ),
    );

    if (action == _CameraRecoveryAction.openSettings) {
      await _permissionService.openSystemSettings();
      final updatedStatus = await Permission.camera.status;
      if (updatedStatus.isGranted) {
        return await _performScan();
      }
      return await _showAlternativeConnectionMethod();
    }

    if (action == _CameraRecoveryAction.manual) {
      return await _showAlternativeConnectionMethod();
    }

    return null;
  }
}

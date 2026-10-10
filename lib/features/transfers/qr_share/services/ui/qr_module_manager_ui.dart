part of '../qr_module_manager.dart';

enum _CameraRecoveryAction {
  openSettings,
  manual,
}

extension QRModuleManagerUI on QRModuleManager {
  /// Asks the user to confirm before sending files to a scanned QR target.
  ///
  /// Returns true when the user taps Send, false on Cancel/dismiss.
  /// Keep this gate: QR stickers can be swapped by an attacker.
  Future<bool> confirmQrSend(QRConnectionTarget target) async {
    var confirmed = false;
    await Zap.dialog(
      AppConfirmDialog(
        titleText:
            AppCopy.text('ui330fe8a5', [(target.displayName).toString()]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppCopy.text('ui86b3c8a8'),
            ),
            const SizedBox(height: 12),
            Text(AppCopy.text('ui7d564449', [(target.displayName).toString()])),
            Text(AppCopy.text('ui58007d04', [(target.shortUid).toString()])),
          ],
        ),
        secondaryLabel: AppCopy.text('ui35afca3b'),
        onSecondary: () => Zap.back(),
        primaryLabel: AppCopy.text('uif28e14cf'),
        onPrimary: () {
          confirmed = true;
          Zap.back();
        },
      ),
    );
    return confirmed;
  }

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

    await Zap.dialog(
      AppConfirmDialog(
        titleText: AppCopy.text('ui65293d55'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppCopy.text('uia16fe8e4'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: AppCopy.text('uicbc2fe2'),
                hintText: AppCopy.text('uief97074d'),
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        secondaryLabel: AppCopy.text('ui35afca3b'),
        onSecondary: () => Zap.back(),
        primaryLabel: AppCopy.text('uidb89a899'),
        onPrimary: () {
          result = controller.text.trim();
          Zap.back();
        },
      ),
    );

    controller.dispose();
    return result;
  }

  Future<String?> _recoverCameraAccess(PermissionStatus status) async {
    final action = await Zap.dialog<_CameraRecoveryAction>(
      AppConfirmDialog(
        titleText: AppCopy.text('ui659f8cca'),
        contentText: status.isPermanentlyDenied || status.isRestricted
            ? AppCopy.text('uid014e1bd')
            : AppCopy.text('uic55522fc'),
        primaryLabel: AppCopy.text('ui1336b4d6'),
        onPrimary: () => Zap.back(result: _CameraRecoveryAction.openSettings),
        secondaryLabel: AppCopy.text('ui34462'),
        onSecondary: () => Zap.back(result: _CameraRecoveryAction.manual),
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

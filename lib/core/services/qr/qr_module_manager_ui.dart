part of 'qr_module_manager.dart';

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

  /// Shows an alternative connection method dialog for platforms
  /// without camera support.
  ///
  /// Allows users to manually enter a connection code or device ID.
  ///
  /// Returns the entered connection data, or null if cancelled.
  Future<String?> _showAlternativeConnectionMethod() async {
    final TextEditingController controller = TextEditingController();
    String? result;

    await Get.dialog(
      AppDialog(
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
                hintText: 'unishare://connect?id=...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              result = controller.text.trim();
              Get.back();
            },
            child: const Text('Connect'),
          ),
        ],
      ),
    );

    controller.dispose();
    return result;
  }
}

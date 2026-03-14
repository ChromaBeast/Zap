import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:unishare_app/core/utils/capability_detector.dart';
import 'package:unishare_app/core/services/permission_service.dart';
import 'package:unishare_app/core/services/webrtc_manager.dart';
import 'package:unishare_app/core/services/transfer_session_service.dart';
import 'package:unishare_app/core/services/device_service.dart';
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/core/widgets/app_dialog.dart';
import 'package:unishare_app/core/widgets/app_toast.dart';

/// QR Module Manager for handling QR code scanning and generation
/// with platform-appropriate behavior.
///
/// Provides:
/// - Full QR scanning and generation on mobile platforms (Android, iOS)
/// - QR generation only on desktop platforms (Windows, macOS, Linux)
/// - Alternative connection methods when scanning is unavailable
class QRModuleManager extends GetxService {
  static QRModuleManager get to => Get.find<QRModuleManager>();

  final PermissionService _permissionService = Get.find<PermissionService>();

  /// Returns true if the platform supports QR code scanning
  bool get canScan => CapabilityDetector.hasCameraSupport();

  /// Returns true if the platform supports QR code generation
  bool get canGenerate => CapabilityDetector.hasQRGenerationSupport();

  /// Scans a QR code using the device camera.
  ///
  /// On platforms without camera support, shows an alternative
  /// connection method dialog instead.
  ///
  /// Returns the scanned QR code data, or null if scanning was cancelled
  /// or failed.
  Future<String?> scanQRCode() async {
    if (!canScan) {
      return await _showAlternativeConnectionMethod();
    }

    // Check camera permission before scanning
    final hasPermission = await _permissionService.requestCameraPermission();
    if (!hasPermission) {
      AppToast.info('Camera permission is required to scan QR codes');
      return null;
    }

    return await _performScan();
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

  /// Performs the actual QR code scanning using the mobile scanner.
  ///
  /// Returns the scanned QR code data, or null if scanning was cancelled.
  Future<String?> _performScan() async {
    final result = await Get.to<String?>(
      () => const _QRScannerScreen(),
      transition: Transition.cupertino,
    );
    return result;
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

  /// Processes a connection URI from a scanned QR code or manual entry.
  ///
  /// Expected format: unishare://connect?id=DEVICE_ID&name=DeviceName&uid=USER_ID
  ///
  /// [uriString] The connection URI to process
  ///
  /// Returns true if the connection was initiated successfully, false otherwise.
  Future<bool> processConnectionUri(String uriString) async {
    try {
      if (!uriString.startsWith('unishare://connect')) {
        AppToast.error(
            'The connection code must start with "unishare://connect"');
        return false;
      }

      final uri = Uri.parse(uriString);
      final id = uri.queryParameters['id'];
      final name = uri.queryParameters['name'];
      final uid = uri.queryParameters['uid'];

      if (id == null || id.isEmpty) {
        AppToast.error('The connection code is missing required information');
        return false;
      }
      if (uid == null || uid.isEmpty) {
        AppToast.error('The connection code is missing user information');
        return false;
      }

      AppToast.info('Connecting to ${name ?? "Unknown Device"}…');

      final deviceService = Get.find<DeviceService>();
      final authService = Get.find<AuthService>();
      final sessionService = Get.find<TransferSessionService>();
      final myDeviceId = deviceService.currentDeviceId;
      if (myDeviceId == null) {
        AppToast.error('Device not registered yet. Try again in a moment.');
        return false;
      }
      final myUid = authService.currentUser?.uid;
      if (myUid == null) {
        AppToast.error('You must be signed in to connect');
        return false;
      }

      final sessionId = await sessionService.createSession(
        recipientUid: uid,
        recipientDeviceId: id,
        senderDeviceId: myDeviceId,
      );

      // Initiate WebRTC connection
      WebRTCManager.to
          .startConnection(id, targetUserId: uid, transferSessionId: sessionId);

      return true;
    } catch (e) {
      AppToast.error('Failed to process connection code', detail: e.toString());
      return false;
    }
  }
}

/// Internal QR scanner screen widget.
///
/// This widget is used internally by QRModuleManager and should not
/// be used directly.
class _QRScannerScreen extends StatefulWidget {
  const _QRScannerScreen();

  @override
  State<_QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<_QRScannerScreen> {
  final MobileScannerController _scannerController = MobileScannerController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  void _handleBarcode(BarcodeCapture capture) {
    if (_isProcessing) return;

    final List<Barcode> barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      if (barcode.rawValue != null) {
        final String code = barcode.rawValue!;
        // Expected format: unishare://connect?ip=192.168.1.5&port=4000&id=DEVICE_ID&name=DeviceName
        if (code.startsWith('unishare://connect')) {
          _isProcessing = true;
          Get.back(result: code);
          break;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => _scannerController.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _scannerController,
            onDetect: _handleBarcode,
          ),
          Positioned(
            bottom: 32,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Point camera at QR code',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}



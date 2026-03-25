part of '../qr_module_manager.dart';

extension QRModuleManagerScanner on QRModuleManager {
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
      appBar: CustomAppBar(
        title: 'Scan QR Code',
        implyLeading: true,
        actions: [
          CustomAppBarButton(
            icon: Icons.flash_on,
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

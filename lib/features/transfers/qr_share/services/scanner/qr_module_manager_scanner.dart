part of '../qr_module_manager.dart';

extension QRModuleManagerScanner on QRModuleManager {
  /// Performs the actual QR code scanning using the mobile scanner.
  ///
  /// Returns the scanned QR code data, or null if scanning was cancelled.
  Future<String?> _performScan() async {
    final result = await AppResources.to<String?>(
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
        if (code.startsWith('AppResources://connect') ||
            code.startsWith('AppResources://person')) {
          _isProcessing = true;
          AppResources.back(result: code);
          break;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            CustomAppBar(
              title: 'Scan QR Code',
              implyLeading: true,
              actions: [
                CustomAppBarButton(
                  icon: Icons.flash_on,
                  onPressed: () => _scannerController.toggleTorch(),
                ),
              ],
            ),
            Expanded(
              child: Stack(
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
                          'Point camera at a AppResources QR code',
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
            ),
          ],
        ),
      ),
    );
  }
}

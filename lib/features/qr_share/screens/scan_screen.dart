import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/qr_module_manager.dart';

/// Screen for scanning QR codes to connect to other devices.
///
/// This screen uses the QRModuleManager to handle platform-specific
/// QR scanning behavior. On platforms without camera support,
/// it will show an alternative connection method.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final QRModuleManager _qrManager = QRModuleManager.to;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _startScanning();
  }

  Future<void> _startScanning() async {
    if (_isProcessing) return;
    _isProcessing = true;

    try {
      final String? code = await _qrManager.scanQRCode();

      if (code != null && code.isNotEmpty) {
        final success = await _qrManager.processConnectionUri(code);
        if (success && mounted) {
          await Future.delayed(const Duration(seconds: 1));
          Get.back(result: true);
        } else if (mounted) {
          // If processing failed, allow retry
          _isProcessing = false;
        }
      } else if (mounted) {
        // User cancelled scanning
        Get.back(result: false);
      }
    } catch (e) {
      if (mounted) {
        Get.snackbar(
          'Error',
          'Failed to scan QR code: $e',
          snackPosition: SnackPosition.BOTTOM,
        );
        Get.back(result: false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR Code')),
      body: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

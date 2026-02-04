import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:unishare_app/core/services/device_service.dart';
import 'package:unishare_app/core/services/webrtc_manager.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final MobileScannerController _scannerController = MobileScannerController();
  final DeviceService _deviceService = Get.find<DeviceService>();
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
          _processConnection(code);
          break;
        }
      }
    }
  }

  Future<void> _processConnection(String uriString) async {
    try {
      final uri = Uri.parse(uriString);
      final ip = uri.queryParameters['ip'];
      final portStr = uri.queryParameters['port'];
      final id = uri.queryParameters['id'];
      final name = uri.queryParameters['name'];
      final uid = uri.queryParameters['uid'];

      if (id != null) {
        Get.snackbar(
            'Device Found', 'Connecting to ${name ?? "Unknown Device"}...');

        // Initiate WebRTC connection
        WebRTCManager.to.startConnection(id, targetUserId: uid);

        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          Get.back(result: true);
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Invalid QR Code');
      _isProcessing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR Code')),
      body: MobileScanner(
        controller: _scannerController,
        onDetect: _handleBarcode,
      ),
    );
  }
}

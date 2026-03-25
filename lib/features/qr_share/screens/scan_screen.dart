import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/sharing/qr/qr_module_manager.dart';
import 'package:unishare_app/core/widgets/surfaces/custom_app_bar.dart';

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
  // Fix #11: track error message to display in-screen instead of just logging
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startScanning();
  }

  Future<void> _startScanning() async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final String? code = await _qrManager.scanQRCode();

      if (code != null && code.isNotEmpty) {
        final success = await _qrManager.processConnectionUri(code);
        if (success && mounted) {
          await Future.delayed(const Duration(seconds: 1));
          Get.back(result: true);
        } else if (mounted) {
          // Processing failed — allow retry
          setState(() {
            _isProcessing = false;
            _errorMessage =
                'Could not connect to the scanned device. Try again.';
          });
        }
      } else if (mounted) {
        // User cancelled scanning
        Get.back(result: false);
      }
    } catch (e) {
      if (mounted) {
        // Fix #11: show error inline, then allow manual retry or dismiss
        setState(() {
          _isProcessing = false;
          _errorMessage = 'Scan failed: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Scan QR Code',
        implyLeading: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: _isProcessing
              ? const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Scanning…'),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_errorMessage != null) ...[
                      Icon(Icons.error_outline,
                          color: Theme.of(context).colorScheme.error, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error),
                      ),
                      const SizedBox(height: 24),
                    ],
                    FilledButton.icon(
                      onPressed: _startScanning,
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text('Scan Again'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => Get.back(result: false),
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

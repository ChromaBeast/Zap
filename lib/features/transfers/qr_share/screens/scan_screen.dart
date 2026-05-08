import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/widgets/surfaces/custom_app_bar.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final QRModuleManager _qrManager = QRModuleManager.to;
  final RemoteShareWorkflow _remoteShare = AppResources.find<RemoteShareWorkflow>();

  bool _isProcessing = false;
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
      final rawCode = await _qrManager.scanQRCode();
      if (rawCode == null || rawCode.isEmpty) {
        if (mounted) AppResources.back(result: false);
        return;
      }

      await _handleConnectionCode(rawCode);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _errorMessage = 'Scan failed: $error';
      });
    }
  }

  Future<void> _handleConnectionCode(String rawCode) async {
    final target = _qrManager.parseConnectionTarget(rawCode);
    if (target == null) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _errorMessage = 'Scan a valid AppResources device QR code.';
      });
      return;
    }

    final success = await _remoteShare.sendSelectedFilesToQrTarget(target);
    if (success && mounted) {
      await Future.delayed(const Duration(seconds: 1));
      AppResources.back(result: true);
      return;
    }

    if (!mounted) return;
    setState(() {
      _isProcessing = false;
      _errorMessage =
          'No files were sent. Scan again or enter the connection code manually.';
    });
  }

  Future<void> _enterManualConnectionCode() async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final rawCode = await _qrManager.enterManualConnectionCode();
      if (rawCode == null || rawCode.isEmpty) {
        if (!mounted) return;
        setState(() {
          _isProcessing = false;
        });
        return;
      }

      await _handleConnectionCode(rawCode);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _errorMessage = 'Manual entry failed: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const CustomAppBar(
              title: 'Scan QR Code',
              implyLeading: true,
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: _isProcessing
                      ? const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Scanning and preparing send...'),
                          ],
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_errorMessage != null) ...[
                              Icon(
                                Icons.error_outline,
                                color: Theme.of(context).colorScheme.error,
                                size: 48,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _errorMessage!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],
                            FilledButton.icon(
                              onPressed: _startScanning,
                              icon: const Icon(Icons.qr_code_scanner),
                              label: const Text('Scan Again'),
                            ),
                            const SizedBox(height: 12),
                            TextButton.icon(
                              onPressed: _enterManualConnectionCode,
                              icon: const Icon(Icons.keyboard_alt_rounded),
                              label: const Text('Enter Code Manually'),
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: () => AppResources.back(result: false),
                              child: const Text('Cancel'),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

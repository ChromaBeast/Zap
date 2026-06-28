import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/state/app_runtime.dart';

part 'scan_screen_frame.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final QRModuleManager _qrManager = QRModuleManager.to;
  final RemoteShareWorkflow _remoteShare = Zap.find<RemoteShareWorkflow>();
  final MobileScannerController _scannerController = MobileScannerController();

  bool _isProcessing = false;
  bool _success = false;
  String? _detectedName;
  String? _errorMessage;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  void _handleBarcode(BarcodeCapture capture) {
    if (_isProcessing || _success) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue != null) {
      final code = barcode!.rawValue!;
      if (code.startsWith('Zap://connect') || code.startsWith('Zap://person')) {
        final target = _qrManager.parseConnectionTarget(code);
        if (target != null) {
          setState(() {
            _success = true;
            _detectedName = target.displayName;
          });
          _handleConnectionCode(code);
        }
      }
    }
  }

  Future<void> _handleConnectionCode(String rawCode) async {
    setState(() => _isProcessing = true);
    final target = _qrManager.parseConnectionTarget(rawCode);
    if (target == null) {
      setState(() {
        _isProcessing = false;
        _success = false;
        _errorMessage = 'Invalid QR code';
      });
      return;
    }

    final sent = await _remoteShare.sendSelectedFilesToQrTarget(target);
    if (sent && mounted) {
      await Future.delayed(const Duration(milliseconds: 1500));
      Zap.back(result: true);
      return;
    }

    if (!mounted) return;
    setState(() {
      _isProcessing = false;
      _success = false;
      _errorMessage = 'File send failed';
    });
  }

  void _showManualEntrySheet() {
    final textController = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return AppBottomSheet(
          title: 'Enter Code',
          child: Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom +
                    AppTokens.space24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  label: 'Connection Code',
                  controller: textController,
                  prefixIcon: const Icon(LucideIcons.keyboard),
                ),
                const SizedBox(height: AppTokens.space20),
                AppButton(
                  label: 'Connect',
                  fullWidth: true,
                  onTap: () {
                    Navigator.of(context).pop();
                    final code = textController.text.trim();
                    if (code.isNotEmpty) {
                      _handleConnectionCode('Zap://connect?id=$code');
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.bgDark,
      body: Stack(
        children: [
          Positioned.fill(
            child: MobileScanner(
              controller: _scannerController,
              onDetect: _handleBarcode,
            ),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: _CutoutPainter(),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AppAppBar(
              titleText: 'Scan Code',
              leading: AppIconButton(
                icon: LucideIcons.arrow_left,
                onTap: () => Zap.back(result: false),
              ),
              actions: [
                AppIconButton(
                  icon: Icons.flash_on_rounded,
                  onTap: () => _scannerController.toggleTorch(),
                ),
                const SizedBox(width: AppTokens.space12),
              ],
            ),
          ),
          Center(
            child: _ScanFrame(success: _success),
          ),
          Positioned(
            left: AppTokens.space20,
            right: AppTokens.space20,
            bottom: AppTokens.space32,
            child: _buildStatusPanel(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPanel() {
    return AppGlassCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_success) ...[
            AppStatusBadge(
              status: AppStatus.success,
              label: 'Sending to ${_detectedName ?? "Device"}',
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              'Connection established',
              style: AppTokens.bodyMd.copyWith(color: AppTokens.inkPrimaryDk),
            ),
          ] else if (_errorMessage != null) ...[
            AppStatusBadge(
              status: AppStatus.error,
              label: _errorMessage!,
            ),
            const SizedBox(height: AppTokens.space16),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Try Again',
                    variant: AppButtonVariant.ghost,
                    onTap: () => setState(() => _errorMessage = null),
                  ),
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: AppButton(
                    label: 'Enter Code',
                    variant: AppButtonVariant.secondary,
                    onTap: _showManualEntrySheet,
                  ),
                ),
              ],
            ),
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: AppTokens.signalBlue),
                ),
                const SizedBox(width: AppTokens.space12),
                Text(
                  'Scanning connection QR...',
                  style:
                      AppTokens.bodyMd.copyWith(color: AppTokens.inkPrimaryDk),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space16),
            AppButton(
              label: 'Manual Code',
              variant: AppButtonVariant.secondary,
              fullWidth: true,
              onTap: _showManualEntrySheet,
            ),
          ],
        ],
      ),
    );
  }
}

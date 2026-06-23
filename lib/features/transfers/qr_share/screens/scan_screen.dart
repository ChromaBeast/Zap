import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:zap/core/theme/zap_tokens.dart';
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
        return ZapBottomSheet(
          title: 'Enter Code',
          child: Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom +
                    ZapTokens.space24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ZapTextField(
                  label: 'Connection Code',
                  controller: textController,
                  prefixIcon: const Icon(LucideIcons.keyboard),
                ),
                const SizedBox(height: ZapTokens.space20),
                ZapButton(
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
      backgroundColor: ZapTokens.bgDark,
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
            child: ZapAppBar(
              titleText: 'Scan Code',
              leading: ZapIconButton(
                icon: LucideIcons.arrow_left,
                onTap: () => Zap.back(result: false),
              ),
              actions: [
                ZapIconButton(
                  icon: Icons.flash_on_rounded,
                  onTap: () => _scannerController.toggleTorch(),
                ),
                const SizedBox(width: ZapTokens.space12),
              ],
            ),
          ),
          Center(
            child: _ScanFrame(success: _success),
          ),
          Positioned(
            left: ZapTokens.space20,
            right: ZapTokens.space20,
            bottom: ZapTokens.space32,
            child: _buildStatusPanel(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPanel() {
    return ZapGlassCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_success) ...[
            ZapStatusBadge(
              status: ZapStatus.success,
              label: 'Sending to ${_detectedName ?? "Device"}',
            ),
            const SizedBox(height: ZapTokens.space8),
            Text(
              'Connection established',
              style: ZapTokens.bodyMd.copyWith(color: ZapTokens.inkPrimaryDk),
            ),
          ] else if (_errorMessage != null) ...[
            ZapStatusBadge(
              status: ZapStatus.error,
              label: _errorMessage!,
            ),
            const SizedBox(height: ZapTokens.space16),
            Row(
              children: [
                Expanded(
                  child: ZapButton(
                    label: 'Try Again',
                    variant: ZapButtonVariant.ghost,
                    onTap: () => setState(() => _errorMessage = null),
                  ),
                ),
                const SizedBox(width: ZapTokens.space12),
                Expanded(
                  child: ZapButton(
                    label: 'Enter Code',
                    variant: ZapButtonVariant.secondary,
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
                      strokeWidth: 2, color: ZapTokens.signalBlue),
                ),
                const SizedBox(width: ZapTokens.space12),
                Text(
                  'Scanning connection QR...',
                  style:
                      ZapTokens.bodyMd.copyWith(color: ZapTokens.inkPrimaryDk),
                ),
              ],
            ),
            const SizedBox(height: ZapTokens.space16),
            ZapButton(
              label: 'Manual Code',
              variant: ZapButtonVariant.secondary,
              fullWidth: true,
              onTap: _showManualEntrySheet,
            ),
          ],
        ],
      ),
    );
  }
}

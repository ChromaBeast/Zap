import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/capability_detector.dart';

part 'scan_screen_frame.dart';
part 'scan_screen_manual_entry.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final QRModuleManager _qrManager = QRModuleManager.to;
  final RemoteShareWorkflow _remoteShare = Zap.find<RemoteShareWorkflow>();

  /// Only created on camera-capable platforms; desktop renders manual entry.
  MobileScannerController? _scannerController;

  bool get _cameraSupported => CapabilityDetector.hasCameraSupport();

  bool _isProcessing = false;
  bool _success = false;
  String? _detectedName;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (_cameraSupported) {
      _scannerController = MobileScannerController();
    }
  }

  @override
  void dispose() {
    _scannerController?.dispose();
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

    // Never auto-send: the QR could be a swapped sticker. Let the user
    // confirm the device name before any files move.
    final confirmed = await _qrManager.confirmQrSend(target);
    if (!confirmed) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _success = false;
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

  @override
  Widget build(BuildContext context) {
    // Scan window tracks the shorter viewport edge so the guide stays aligned
    // with the decode region on phones, tablets, and desktop cameras alike.
    final screen = MediaQuery.sizeOf(context);
    final scanSide =
        math.min(screen.width, screen.height).clamp(200.0, 280.0).toDouble();
    return Scaffold(
      backgroundColor: AppTokens.bgDark,
      body: Stack(
        children: [
          if (!_cameraSupported)
            Positioned.fill(child: _buildManualEntryBody())
          else ...[
            Positioned.fill(
              child: MobileScanner(
                controller: _scannerController,
                onDetect: _handleBarcode,
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: _CutoutPainter(cutoutSide: scanSide),
              ),
            ),
          ],
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AppAppBar(
              titleText: 'Scan code',
              leading: AppIconButton(
                icon: LucideIcons.arrow_left,
                onTap: () => Zap.back(result: false),
              ),
              actions: [
                if (_cameraSupported)
                  AppIconButton(
                    icon: Icons.flash_on_rounded,
                    onTap: () => _scannerController?.toggleTorch(),
                  ),
                const SizedBox(width: AppTokens.space12),
              ],
            ),
          ),
          if (_cameraSupported) ...[
            Center(
              child: _ScanFrame(success: _success, side: scanSide),
            ),
            Positioned(
              left: AppTokens.space20,
              right: AppTokens.space20,
              bottom: AppTokens.space32,
              child: _buildStatusPanel(),
            ),
          ],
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
                    label: 'Try again',
                    variant: AppButtonVariant.ghost,
                    onTap: () => setState(() => _errorMessage = null),
                  ),
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: AppButton(
                    label: 'Enter code',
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
                  'Scanning connection QR…',
                  style:
                      AppTokens.bodyMd.copyWith(color: AppTokens.inkPrimaryDk),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space16),
            AppButton(
              label: 'Manual code',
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

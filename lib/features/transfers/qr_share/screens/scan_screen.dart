import 'package:zap/core/theme/app_directional_icons.dart';
import 'package:zap/l10n/app_copy.dart';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/capability_detector.dart';

part 'scan_screen_frame.dart';
part 'scan_screen_manual_entry.dart';
part 'scan_screen_status_panel.dart';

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

  void _clearError() {
    setState(() => _errorMessage = null);
  }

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
        _errorMessage = AppCopy.text('uiInvalidQrCode');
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
      _errorMessage = AppCopy.text('uiFileSendFailed');
    });
  }

  @override
  Widget build(BuildContext context) {
    // Scan window tracks the shorter viewport edge so the guide stays aligned
    // with the decode region on phones, tablets, and desktop cameras alike.
    final screen = MediaQuery.sizeOf(context);
    final scanSide =
        math.min(screen.width, screen.height).clamp(200.0, 280.0).toDouble();
    return ListenableBuilder(
      listenable: _scannerController ?? _qrManager,
      builder: (context, _) {
        final cameraReady =
            _cameraSupported && _scannerController?.value.error == null;
        return Scaffold(
          backgroundColor: AppColorSchemes.dark.surface,
          body: Stack(
            children: [
              if (!cameraReady)
                Positioned.fill(child: _buildManualEntryBody())
              else ...[
                Positioned.fill(
                  child: MobileScanner(
                    controller: _scannerController,
                    onDetect: _handleBarcode,
                    errorBuilder: (context, error) => _buildManualEntryBody(),
                  ),
                ),
                Positioned.fill(
                  child: CustomPaint(
                    painter: _CutoutPainter(cutoutSide: scanSide),
                  ),
                ),
              ],
              _ScanTopBar(
                cameraReady: cameraReady,
                scannerController: _scannerController,
                showManualEntrySheet: _showManualEntrySheet,
              ),
              if (cameraReady) ...[
                Center(
                  child: _ScanFrame(success: _success, side: scanSide),
                ),
                Positioned(
                  left: AppTokens.space20,
                  right: AppTokens.space20,
                  bottom: AppTokens.space32,
                  child: _ScanStatusPanel(
                    success: _success,
                    detectedName: _detectedName,
                    errorMessage: _errorMessage,
                    clearError: _clearError,
                    showManualEntrySheet: _showManualEntrySheet,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ScanTopBar extends StatelessWidget {
  const _ScanTopBar({
    required this.cameraReady,
    required this.scannerController,
    required this.showManualEntrySheet,
  });

  final bool cameraReady;
  final MobileScannerController? scannerController;
  final void Function() showManualEntrySheet;

  @override
  Widget build(BuildContext context) {
    final scannerController = this.scannerController;
    return Positioned(
      top: 0,
      left: AppTokens.space12,
      right: 0,
      // The page is always dark (camera or its stand-in), so the bar
      // takes the dark scheme; the light one drew its title in
      // near-black on black.
      child: Theme(
        data: Theme.of(context).copyWith(colorScheme: AppColorSchemes.dark),
        child: AppAppBar(
          titleText: AppCopy.text('ui7a27ff7d'),
          leading: AppIconButton(
            icon: AppDirectionalIcons.arrowLeft,
            onTap: () => Zap.back(result: false),
          ),
          actions: [
            if (cameraReady && !AppPlatform.isWeb)
              AppIconButton(
                icon: Icons.flash_on_rounded,
                onTap: () => scannerController?.toggleTorch(),
              ),
            if (cameraReady) ...[
              const SizedBox(width: AppTokens.space8),
              AppIconButton(
                icon: LucideIcons.keyboard,
                tooltip: AppCopy.text('ui14f08730'),
                onTap: showManualEntrySheet,
              ),
            ],
            const SizedBox(width: AppTokens.space12),
          ],
        ),
      ),
    );
  }
}

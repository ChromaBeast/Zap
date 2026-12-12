import 'package:zap/core/theme/app_directional_icons.dart';
import 'package:zap/l10n/app_copy.dart';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/theme/desktop_platform.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/friends/models/person_link.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/features/transfers/qr_share/services/scan_code_gate.dart';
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

  /// One message per rejected code, not one per camera frame.
  final ScanCodeGate _gate = ScanCodeGate();

  void _handleBarcode(BarcodeCapture capture) {
    if (_isProcessing || _success) return;
    final code = capture.barcodes.firstOrNull?.rawValue?.trim();
    if (code == null || code.isEmpty || !_gate.allows(code)) return;

    switch (classifyScannedCode(code)) {
      case ScannedCodeKind.connect:
        _handleConnectionCode(code);
      case ScannedCodeKind.person:
        _gate.reject(code);
        AppToast.info(
          AppCopy.text('uiFriendCodeScanHint'),
          actionLabel: AppCopy.text('uif955511d'),
          onAction: () => Zap.toNamed(
            AppRoutes.addFriend,
            arguments: PersonLink.tryParse(code),
          ),
        );
      case ScannedCodeKind.foreign:
        _gate.reject(code);
        AppToast.error(AppCopy.text('uiInvalidQrCode'));
    }
  }

  Future<void> _handleConnectionCode(String rawCode) async {
    setState(() => _isProcessing = true);
    String? reason;
    final target = _qrManager.parseConnectionTarget(
      rawCode,
      onError: (message) => reason = message,
    );
    if (target == null) {
      _gate.reject(rawCode);
      setState(() {
        _isProcessing = false;
        _success = false;
        _errorMessage = reason ?? AppCopy.text('uiInvalidQrCode');
      });
      return;
    }
    setState(() {
      _success = true;
      _detectedName = target.displayName;
    });

    // Never auto-send: the QR could be a swapped sticker. Let the user
    // confirm the device name before any files move.
    final confirmed = await _qrManager.confirmQrSend(target);
    if (!confirmed) {
      if (!mounted) return;
      _gate.reject(rawCode);
      setState(() {
        _isProcessing = false;
        _success = false;
      });
      return;
    }

    final sent = await _remoteShare.sendSelectedFilesToQrTarget(target);
    if (sent && mounted) {
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return;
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
        // Desktop without a camera shows an ordinary page, not a dark stand-in.
        final plainSurface = isDesktopTarget && !cameraReady;
        return Scaffold(
          backgroundColor: plainSurface
              ? AppTokens.backgroundFor(context)
              : AppColorSchemes.dark.surface,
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
                darkBar: !plainSurface,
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

class _TorchButton extends StatelessWidget {
  const _TorchButton({required this.controller});

  final MobileScannerController? controller;

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller == null) return const SizedBox.shrink();
    return ValueListenableBuilder<MobileScannerState>(
      valueListenable: controller,
      builder: (context, state, _) {
        final on = state.torchState == TorchState.on;
        final label = AppCopy.text(on ? 'uiTorchOff' : 'uiTorchOn');
        return AppIconButton(
          icon: on ? Icons.flash_on_rounded : Icons.flash_off_rounded,
          tooltip: label,
          semanticLabel: label,
          color: on ? AppTokens.signalBlue : null,
          onTap: () => controller.toggleTorch(),
        );
      },
    );
  }
}

class _ScanTopBar extends StatelessWidget {
  const _ScanTopBar({
    required this.cameraReady,
    required this.darkBar,
    required this.scannerController,
    required this.showManualEntrySheet,
  });

  final bool cameraReady;
  final bool darkBar;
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
        data: darkBar
            ? Theme.of(context).copyWith(colorScheme: AppColorSchemes.dark)
            : Theme.of(context),
        child: AppAppBar(
          titleText: AppCopy.text('ui7a27ff7d'),
          leading: AppIconButton(
            icon: AppDirectionalIcons.arrowLeft,
            onTap: () => Zap.back(result: false),
          ),
          actions: [
            if (cameraReady && !AppPlatform.isWeb)
              _TorchButton(controller: scannerController),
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

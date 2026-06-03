import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/state/app_runtime.dart';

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
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom + ZapTokens.space24),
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
                icon: LucideIcons.arrowLeft,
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
                  child: CircularProgressIndicator(strokeWidth: 2, color: ZapTokens.signalBlue),
                ),
                const SizedBox(width: ZapTokens.space12),
                Text(
                  'Scanning connection QR...',
                  style: ZapTokens.bodyMd.copyWith(color: ZapTokens.inkPrimaryDk),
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

class _CutoutPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPath = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final cutoutPath = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width / 2, size.height / 2),
          width: 260,
          height: 260,
        ),
        const Radius.circular(ZapTokens.r24),
      ));

    final path = Path.combine(PathOperation.difference, backgroundPath, cutoutPath);
    final paint = Paint()..color = ZapTokens.bgDark.withValues(alpha: 0.60);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CutoutPainter oldDelegate) => false;
}

class _ScanFrame extends StatefulWidget {
  final bool success;

  const _ScanFrame({required this.success});

  @override
  State<_ScanFrame> createState() => _ScanFrameState();
}

class _ScanFrameState extends State<_ScanFrame> with SingleTickerProviderStateMixin {
  late final AnimationController _lineController;

  @override
  void initState() {
    super.initState();
    _lineController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant _ScanFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.success && _lineController.isAnimating) {
      _lineController.stop();
    } else if (!widget.success && !_lineController.isAnimating) {
      _lineController.repeat();
    }
  }

  @override
  void dispose() {
    _lineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frameColor = widget.success ? ZapTokens.signalGreen : ZapTokens.signalBlue;
    return SizedBox(
      width: 260,
      height: 260,
      child: Stack(
        children: [
          CustomPaint(
            size: const Size(260, 260),
            painter: _CornersPainter(color: frameColor),
          ),
          if (!widget.success)
            AnimatedBuilder(
              animation: _lineController,
              builder: (context, _) {
                final y = _lineController.value * 260;
                return Positioned(
                  top: y,
                  left: 4,
                  right: 4,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          ZapTokens.signalBlue,
                          ZapTokens.signalBlue.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _CornersPainter extends CustomPainter {
  final Color color;

  const _CornersPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    const double length = 24.0;
    canvas
      ..drawLine(Offset.zero, const Offset(length, 0), paint)
      ..drawLine(Offset.zero, const Offset(0, length), paint)
      ..drawLine(Offset(size.width, 0), Offset(size.width - length, 0), paint)
      ..drawLine(Offset(size.width, 0), Offset(size.width, length), paint)
      ..drawLine(Offset(0, size.height), Offset(length, size.height), paint)
      ..drawLine(Offset(0, size.height), Offset(0, size.height - length), paint)
      ..drawLine(Offset(size.width, size.height), Offset(size.width - length, size.height), paint)
      ..drawLine(Offset(size.width, size.height), Offset(size.width, size.height - length), paint);
  }

  @override
  bool shouldRepaint(covariant _CornersPainter oldDelegate) => oldDelegate.color != color;
}

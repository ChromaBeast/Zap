import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_card.dart';

/// Animated QR Code display with corner L-brackets that draw in on mount.
class ZapQRDisplay extends StatefulWidget {
  final String data;
  final double size;
  final bool branded;

  const ZapQRDisplay({
    super.key,
    required this.data,
    this.size = 260,
    this.branded = true,
  });

  @override
  State<ZapQRDisplay> createState() => _ZapQRDisplayState();
}

class _ZapQRDisplayState extends State<ZapQRDisplay> with TickerProviderStateMixin {
  late final AnimationController _scaleController;
  late final AnimationController _bracketsController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _bracketsAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scaleAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: ZapMotion.spring),
    );

    _bracketsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _bracketsAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _bracketsController, curve: ZapMotion.decel),
    );

    _scaleController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        _bracketsController.forward();
      }
    });
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _bracketsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final innerQrSize = widget.size - 32;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Center(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              ZapCard(
                glow: ZapTokens.signalBlue,
                padding: const EdgeInsets.all(ZapTokens.space16),
                child: Container(
                  width: innerQrSize,
                  height: innerQrSize,
                  padding: const EdgeInsets.all(ZapTokens.space16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(ZapTokens.r16),
                  ),
                  child: QrImageView(
                    data: widget.data,
                    backgroundColor: Colors.white,
                    eyeStyle: const QrEyeStyle(
                      color: Colors.black,
                      eyeShape: QrEyeShape.square,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      color: Colors.black,
                      dataModuleShape: QrDataModuleShape.square,
                    ),
                  ),
                ),
              ),
              IgnorePointer(
                child: AnimatedBuilder(
                  animation: _bracketsAnimation,
                  builder: (context, _) => CustomPaint(
                    size: Size(widget.size, widget.size),
                    painter: _AnimatableCornersPainter(
                      progress: _bracketsAnimation.value,
                    ),
                  ),
                ),
              ),
              if (widget.branded)
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: ZapTokens.bgDark,
                    borderRadius: BorderRadius.circular(ZapTokens.r12),
                    boxShadow: ZapTokens.glow(ZapTokens.signalBlue, 18),
                  ),
                  child: const Icon(
                    LucideIcons.zap,
                    color: ZapTokens.signalBlue,
                    size: 24,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatableCornersPainter extends CustomPainter {
  final double progress;

  const _AnimatableCornersPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ZapTokens.signalBlue
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final length = 24.0 * progress;
    const inset = 4.0;
    final maxX = size.width - inset;
    final maxY = size.height - inset;

    canvas
      ..drawLine(Offset(inset, inset), Offset(inset + length, inset), paint)
      ..drawLine(Offset(inset, inset), Offset(inset, inset + length), paint)
      ..drawLine(Offset(maxX, inset), Offset(maxX - length, inset), paint)
      ..drawLine(Offset(maxX, inset), Offset(maxX, inset + length), paint)
      ..drawLine(Offset(inset, maxY), Offset(inset + length, maxY), paint)
      ..drawLine(Offset(inset, maxY), Offset(inset, maxY - length), paint)
      ..drawLine(Offset(maxX, maxY), Offset(maxX - length, maxY), paint)
      ..drawLine(Offset(maxX, maxY), Offset(maxX, maxY - length), paint);
  }

  @override
  bool shouldRepaint(covariant _AnimatableCornersPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

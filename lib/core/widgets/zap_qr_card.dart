import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_icon_button.dart';

/// Branded QR code card with corner brackets and optional copy action.
class ZapQRCard extends StatelessWidget {
  final String data;
  final double size;
  final VoidCallback? onCopy;
  final Widget? center;

  const ZapQRCard({
    super.key,
    required this.data,
    this.size = 240,
    this.onCopy,
    this.center,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    return ZapCard(
      glow: primaryColor,
      padding: const EdgeInsets.all(ZapTokens.space16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            padding: const EdgeInsets.all(ZapTokens.space16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(ZapTokens.r16),
            ),
            child: QrImageView(
              data: data,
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
          CustomPaint(size: Size(size, size), painter: _QrCornersPainter(color: primaryColor)),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: ZapTokens.bgDark,
              borderRadius: BorderRadius.circular(ZapTokens.r12),
              boxShadow: ZapTokens.glow(primaryColor, 18),
            ),
            child: center ??
                Icon(
                  LucideIcons.zap,
                  color: primaryColor,
                  size: 24,
                ),
          ),
          if (onCopy != null)
            Positioned(
              right: 4,
              bottom: 4,
              child: ZapIconButton(
                icon: LucideIcons.copy,
                tooltip: 'Copy code',
                onTap: onCopy,
                size: 40,
                glow: true,
              ),
            ),
        ],
      ),
    );
  }
}

class _QrCornersPainter extends CustomPainter {
  final Color color;

  _QrCornersPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    const length = 30.0;
    const inset = 8.0;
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

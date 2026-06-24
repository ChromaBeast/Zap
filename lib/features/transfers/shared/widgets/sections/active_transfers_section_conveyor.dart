part of 'active_transfers_section.dart';

class _ConveyorBelt extends StatelessWidget {
  const _ConveyorBelt({
    required this.transferCount,
    required this.attentionCount,
  });

  final int transferCount;
  final int attentionCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space16),
      child: Semantics(
        label:
            '$transferCount active transfer(s) on the transfer conveyor',
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: ZapTokens.signalBlue.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(ZapTokens.r16),
            border: Border.all(
              color: ZapTokens.signalBlue.withValues(alpha: 0.14),
            ),
          ),
          child: CustomPaint(
            painter: _ConveyorPainter(
              transferCount: transferCount,
              attentionCount: attentionCount,
              color: ZapTokens.signalBlue,
              warningColor: ZapTokens.signalAmber,
            ),
            child: Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: ZapTokens.space12),
                child: Text(
                  '$transferCount moving',
                  style: ZapTokens.label.copyWith(
                    color: ZapTokens.textFor(context),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConveyorPainter extends CustomPainter {
  const _ConveyorPainter({
    required this.transferCount,
    required this.attentionCount,
    required this.color,
    required this.warningColor,
  });

  final int transferCount;
  final int attentionCount;
  final Color color;
  final Color warningColor;

  @override
  void paint(Canvas canvas, Size size) {
    final beltPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.36);
    final y = size.height / 2;
    canvas.drawLine(
      Offset(18, y),
      Offset(size.width - 18, y),
      beltPaint,
    );

    final segmentPaint = Paint()..style = PaintingStyle.fill;
    final segmentCount = math.max(4, transferCount + 3);
    for (var i = 0; i < segmentCount; i++) {
      final x = 22 + (i / (segmentCount - 1)) * (size.width - 80);
      final isAttention = attentionCount > 0 && i == 0;
      segmentPaint.color = (isAttention ? warningColor : color).withValues(
        alpha: 0.36,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, y),
            width: 18,
            height: 12,
          ),
          const Radius.circular(4),
        ),
        segmentPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ConveyorPainter oldDelegate) =>
      oldDelegate.transferCount != transferCount ||
      oldDelegate.attentionCount != attentionCount ||
      oldDelegate.color != color ||
      oldDelegate.warningColor != warningColor;
}

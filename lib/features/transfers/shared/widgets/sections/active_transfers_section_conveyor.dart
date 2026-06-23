part of 'active_transfers_section.dart';

class _ConveyorBelt extends StatefulWidget {
  const _ConveyorBelt({
    required this.transferCount,
    required this.attentionCount,
  });

  final int transferCount;
  final int attentionCount;

  @override
  State<_ConveyorBelt> createState() => _ConveyorBeltState();
}

class _ConveyorBeltState extends State<_ConveyorBelt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: ZapMotion.transferDuration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space16),
      child: Semantics(
        label:
            '${widget.transferCount} active transfer(s) moving through the transfer conveyor',
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: ZapTokens.signalBlue.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(ZapTokens.r16),
            border: Border.all(
              color: ZapTokens.signalBlue.withValues(alpha: 0.14),
            ),
          ),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: _ConveyorPainter(
                  progress: _controller.value,
                  transferCount: widget.transferCount,
                  attentionCount: widget.attentionCount,
                  color: ZapTokens.signalBlue,
                  warningColor: ZapTokens.signalAmber,
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: ZapTokens.space12),
                    child: Text(
                      '${widget.transferCount} moving',
                      style: ZapTokens.label.copyWith(
                        color: ZapTokens.textFor(context),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ConveyorPainter extends CustomPainter {
  const _ConveyorPainter({
    required this.progress,
    required this.transferCount,
    required this.attentionCount,
    required this.color,
    required this.warningColor,
  });

  final double progress;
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
      final phase = (progress + i / segmentCount) % 1;
      final x = 22 + phase * (size.width - 80);
      final lift = math.sin(phase * math.pi) * 7;
      final isAttention = attentionCount > 0 && i == 0;
      segmentPaint.color = (isAttention ? warningColor : color).withValues(
        alpha: 0.18 + (1 - phase) * 0.36,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, y - lift),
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
      oldDelegate.progress != progress ||
      oldDelegate.transferCount != transferCount ||
      oldDelegate.attentionCount != attentionCount ||
      oldDelegate.color != color ||
      oldDelegate.warningColor != warningColor;
}

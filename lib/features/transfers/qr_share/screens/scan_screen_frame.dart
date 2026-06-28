part of 'scan_screen.dart';

class _CutoutPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final cutoutPath = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width / 2, size.height / 2),
          width: 260,
          height: 260,
        ),
        const Radius.circular(AppTokens.r24),
      ));

    final path = Path.combine(
      PathOperation.difference,
      backgroundPath,
      cutoutPath,
    );
    final paint = Paint()..color = AppTokens.bgDark.withValues(alpha: 0.60);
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

class _ScanFrameState extends State<_ScanFrame>
    with SingleTickerProviderStateMixin {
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
    final frameColor =
        widget.success ? AppTokens.signalGreen : AppTokens.signalBlue;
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
                          AppTokens.signalBlue,
                          AppTokens.signalBlue.withValues(alpha: 0),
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
      ..drawLine(
        Offset(size.width, size.height),
        Offset(size.width - length, size.height),
        paint,
      )
      ..drawLine(
        Offset(size.width, size.height),
        Offset(size.width, size.height - length),
        paint,
      );
  }

  @override
  bool shouldRepaint(covariant _CornersPainter oldDelegate) =>
      oldDelegate.color != color;
}

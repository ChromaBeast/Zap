import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

class AddFilesZone extends StatefulWidget {
  final RemoteShareWorkflow controller;

  const AddFilesZone({super.key, required this.controller});

  @override
  State<AddFilesZone> createState() => _AddFilesZoneState();
}

class _AddFilesZoneState extends State<AddFilesZone> with SingleTickerProviderStateMixin {
  late final AnimationController _borderController;
  bool _isDragOver = false;

  @override
  void initState() {
    super.initState();
    _borderController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _borderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ZapTokens.space20,
        vertical: ZapTokens.space12,
      ),
      child: GestureDetector(
        onTap: () => widget.controller.pickFiles(type: FileType.any),
        child: DragTarget<Object>(
          onWillAcceptWithDetails: (_) {
            setState(() {
              _isDragOver = true;
              _borderController.stop();
            });
            return true;
          },
          onLeave: (_) {
            setState(() {
              _isDragOver = false;
              _borderController.repeat();
            });
          },
          onAcceptWithDetails: (_) {
            setState(() {
              _isDragOver = false;
              _borderController.repeat();
            });
          },
          builder: (context, _, __) {
            return ZapCard(
              glow: _isDragOver ? ZapTokens.signalBlue : null,
              padding: EdgeInsets.zero,
              color: _isDragOver
                  ? ZapTokens.signalBlue.withValues(alpha: 0.08)
                  : ZapTokens.cardFor(context),
              child: CustomPaint(
                painter: _DashedBorderPainter(
                  animationValue: _borderController.value,
                  color: _isDragOver ? ZapTokens.signalBlue : ZapTokens.tertiaryTextFor(context),
                  solid: _isDragOver,
                ),
                child: Container(
                  height: 140,
                  width: double.infinity,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        LucideIcons.plus,
                        color: ZapTokens.tertiaryTextFor(context),
                        size: 32,
                      ),
                      const SizedBox(height: ZapTokens.space12),
                      Text(
                        'Browse files',
                        style: ZapTokens.titleLg.copyWith(
                          color: ZapTokens.textFor(context),
                        ),
                      ),
                      const SizedBox(height: ZapTokens.space4),
                      Text(
                        'Supports files, folders, and archives',
                        style: ZapTokens.bodyMd.copyWith(
                          color: ZapTokens.mutedTextFor(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final double animationValue;
  final Color color;
  final bool solid;

  _DashedBorderPainter({
    required this.animationValue,
    required this.color,
    required this.solid,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(ZapTokens.r16),
      ));

    if (solid) {
      canvas.drawPath(path, paint);
      return;
    }

    const dashWidth = 8.0;
    const dashSpace = 4.0;
    const totalLength = dashWidth + dashSpace;

    for (final metric in path.computeMetrics()) {
      final length = metric.length;
      final startOffset = (animationValue * totalLength) % totalLength;
      var distance = startOffset;
      while (distance < length) {
        final start = distance;
        final end = (distance + dashWidth).clamp(0.0, length);
        canvas.drawPath(metric.extractPath(start, end), paint);
        distance += totalLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.animationValue != animationValue ||
      oldDelegate.color != color ||
      oldDelegate.solid != solid;
}

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

class AddFilesZone extends StatefulWidget {
  final RemoteShareWorkflow controller;

  const AddFilesZone({super.key, required this.controller});

  @override
  State<AddFilesZone> createState() => _AddFilesZoneState();
}

class _AddFilesZoneState extends State<AddFilesZone>
    with SingleTickerProviderStateMixin {
  late final AnimationController _borderController;
  bool _isDragOver = false;
  bool _isHovering = false;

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
    final active = _isDragOver || _isHovering;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ZapTokens.space20,
        vertical: ZapTokens.space12,
      ),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovering = true),
        onExit: (_) => setState(() => _isHovering = false),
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
              return AnimatedSlide(
                offset: Offset(0, active ? -0.018 : 0),
                duration: ZapMotion.hoverDuration,
                curve: ZapMotion.ease,
                child: AnimatedScale(
                  scale: active ? 1.01 : 1,
                  duration: ZapMotion.hoverDuration,
                  curve: ZapMotion.spring,
                  child: ZapCard(
                    glow: active ? ZapTokens.signalBlue : null,
                    elevated: active,
                    padding: EdgeInsets.zero,
                    color: active
                        ? ZapTokens.signalBlue.withValues(alpha: 0.08)
                        : ZapTokens.cardFor(context),
                    child: AnimatedBuilder(
                      animation: _borderController,
                      builder: (context, _) {
                        return CustomPaint(
                          painter: _DashedBorderPainter(
                            animationValue: _borderController.value,
                            color: active
                                ? ZapTokens.signalBlue
                                : ZapTokens.tertiaryTextFor(context),
                            solid: active,
                          ),
                          child: SizedBox(
                            height: 148,
                            width: double.infinity,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                if (active)
                                  Positioned.fill(
                                    child: CustomPaint(
                                      painter: _TrayMagnetPainter(
                                        color: ZapTokens.signalBlue.withValues(
                                          alpha: 0.16,
                                        ),
                                      ),
                                    ),
                                  ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    AnimatedSlide(
                                      offset: Offset(0, active ? -0.08 : 0),
                                      duration: ZapMotion.hoverDuration,
                                      curve: ZapMotion.ease,
                                      child: ZapCard(
                                        elevated: true,
                                        borderRadius: ZapTokens.r12,
                                        padding: const EdgeInsets.all(
                                          ZapTokens.space12,
                                        ),
                                        color: ZapTokens.elevatedFor(context),
                                        glow: active
                                            ? ZapTokens.signalAmber
                                            : null,
                                        child: Icon(
                                          active
                                              ? LucideIcons.cloud_upload
                                              : LucideIcons.folder_up,
                                          color: active
                                              ? ZapTokens.signalBlue
                                              : ZapTokens.textFor(context),
                                          size: 30,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: ZapTokens.space12),
                                    Text(
                                      active
                                          ? 'Release to add files'
                                          : 'Browse or drop files',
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
                              ],
                            ),
                          ),
                        );
                      },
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

class _TrayMagnetPainter extends CustomPainter {
  const _TrayMagnetPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final center = Offset(size.width / 2, size.height / 2 - 8);
    for (final radius in const [34.0, 56.0, 78.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: radius * 2.6,
          height: radius,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TrayMagnetPainter oldDelegate) =>
      oldDelegate.color != color;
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

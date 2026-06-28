import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_status_chip.dart';

class ZapStatusBadge extends StatefulWidget {
  final ZapStatus status;
  final String? label;

  const ZapStatusBadge({
    super.key,
    required this.status,
    this.label,
  });

  @override
  State<ZapStatusBadge> createState() => _ZapStatusBadgeState();
}

class _ZapStatusBadgeState extends State<ZapStatusBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: ZapMotion.slow);
    if (widget.status == ZapStatus.pending) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant ZapStatusBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status == ZapStatus.pending && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (widget.status != ZapStatus.pending) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = switch (widget.status) {
      ZapStatus.success => ZapTokens.signalGreen,
      ZapStatus.warning => ZapTokens.signalAmber,
      ZapStatus.error => ZapTokens.signalRose,
      ZapStatus.pending => Theme.of(context).colorScheme.primary,
    };
    final fallback = switch (widget.status) {
      ZapStatus.success => 'Complete',
      ZapStatus.warning => 'Warning',
      ZapStatus.error => 'Error',
      ZapStatus.pending => 'Pending',
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 14,
          height: 14,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (widget.status == ZapStatus.pending)
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 1.0 + _controller.value * 0.8,
                      child: Opacity(
                        opacity: (1.0 - _controller.value).clamp(0.0, 1.0),
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: ZapTokens.glow(color, 12),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: ZapTokens.space8),
        Text(
          widget.label ?? fallback,
          style:
              ZapTokens.label.copyWith(color: ZapTokens.mutedTextFor(context)),
        ),
      ],
    );
  }
}

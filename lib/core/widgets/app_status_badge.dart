import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_status_chip.dart';

class AppStatusBadge extends StatefulWidget {
  final AppStatus status;
  final String? label;

  const AppStatusBadge({
    super.key,
    required this.status,
    this.label,
  });

  @override
  State<AppStatusBadge> createState() => _ZapStatusBadgeState();
}

class _ZapStatusBadgeState extends State<AppStatusBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppMotion.slow);
    if (widget.status == AppStatus.pending) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant AppStatusBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status == AppStatus.pending && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (widget.status != AppStatus.pending) {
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
      AppStatus.success => AppTokens.signalGreen,
      AppStatus.warning => AppTokens.signalAmber,
      AppStatus.error => AppTokens.signalRose,
      AppStatus.pending => Theme.of(context).colorScheme.primary,
    };
    final fallback = switch (widget.status) {
      AppStatus.success => 'Complete',
      AppStatus.warning => 'Warning',
      AppStatus.error => 'Error',
      AppStatus.pending => 'Pending',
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
              if (widget.status == AppStatus.pending)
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
                  boxShadow: AppTokens.glow(color, 12),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppTokens.space8),
        Text(
          widget.label ?? fallback,
          style:
              AppTokens.label.copyWith(color: AppTokens.mutedTextFor(context)),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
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
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant AppStatusBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
  }

  /// Pending pulses, unless reduced motion is on; other states rest at 0.
  void _syncPulse() {
    if (widget.status == AppStatus.pending) {
      AppMotion.loopUnlessReduced(context, _controller, reverse: true);
    } else {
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
    final color = AppStatusChip.colorFor(context, widget.status);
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
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppTokens.space8),
        Text(
          widget.label ?? fallback,
          style: TextStyle(
            fontFamily: AppTokens.fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppTokens.mutedTextFor(context),
          ),
        ),
      ],
    );
  }
}

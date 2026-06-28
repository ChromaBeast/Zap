part of 'app_button.dart';

enum AppButtonVariant { primary, secondary, ghost, destructive }

enum AppButtonSize { sm, md, lg }

enum ButtonState { idle, success, error }

class _ButtonShimmer extends StatefulWidget {
  const _ButtonShimmer({required this.color});

  final Color color;

  @override
  State<_ButtonShimmer> createState() => _ButtonShimmerState();
}

class _ButtonShimmerState extends State<_ButtonShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.glacial,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey('loading'),
      width: 88,
      height: 6,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTokens.rFull),
              gradient: LinearGradient(
                begin: Alignment(-1 + (_controller.value * 2), 0),
                end: Alignment(1 + (_controller.value * 2), 0),
                colors: [
                  widget.color.withValues(alpha: 0.18),
                  widget.color.withValues(alpha: 0.92),
                  widget.color.withValues(alpha: 0.18),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ZapButtonColors {
  const _ZapButtonColors({
    required this.background,
    required this.foreground,
    required this.border,
  });

  final Color background;
  final Color foreground;
  final Border? border;

  _ZapButtonColors copyWith({
    Color? background,
    Color? foreground,
    Border? border,
  }) {
    return _ZapButtonColors(
      background: background ?? this.background,
      foreground: foreground ?? this.foreground,
      border: border ?? this.border,
    );
  }

  static _ZapButtonColors resolve(
    BuildContext context,
    AppButtonVariant variant,
    bool enabled,
  ) {
    final text = AppTokens.textFor(context);
    final muted = AppTokens.mutedTextFor(context);
    final raised = AppTokens.elevatedFor(context);
    final opacity = enabled ? 1.0 : 0.5;

    return switch (variant) {
      AppButtonVariant.primary => _ZapButtonColors(
          background: Theme.of(context).colorScheme.primary.withValues(alpha: opacity),
          foreground: Colors.white,
          border: null,
        ),
      AppButtonVariant.secondary => _ZapButtonColors(
          background: raised.withValues(alpha: opacity),
          foreground: enabled ? text : muted,
          border: null,
        ),
      AppButtonVariant.ghost => _ZapButtonColors(
          background: Colors.transparent,
          foreground: enabled ? text : muted,
          border: null,
        ),
      AppButtonVariant.destructive => _ZapButtonColors(
          background: AppTokens.signalRose.withValues(alpha: opacity),
          foreground: Colors.white,
          border: null,
        ),
    };
  }
}

class _SuccessPulse extends StatelessWidget {
  const _SuccessPulse();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: const ValueKey('success-pulse'),
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.verificationDuration,
      curve: AppMotion.spring,
      builder: (context, value, _) {
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTokens.r16),
            border: Border.all(
              color: Colors.white.withValues(alpha: (1 - value) * 0.55),
              width: 1 + value * 5,
            ),
          ),
        );
      },
    );
  }
}

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel({
    required this.label,
    required this.icon,
    required this.color,
    required this.small,
  });

  final String label;
  final IconData? icon;
  final Color color;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Row(
      key: const ValueKey('label'),
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: small ? 16 : 18, color: color),
          const SizedBox(width: AppTokens.space8),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTokens.label.copyWith(
              color: color,
              fontSize: small ? 12 : 13,
            ),
          ),
        ),
      ],
    );
  }
}

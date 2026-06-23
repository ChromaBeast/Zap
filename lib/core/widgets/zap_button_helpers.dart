part of 'zap_button.dart';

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
      duration: ZapMotion.glacial,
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
              borderRadius: BorderRadius.circular(ZapTokens.rFull),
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
    ZapButtonVariant variant,
    bool enabled,
  ) {
    final text = ZapTokens.textFor(context);
    final muted = ZapTokens.mutedTextFor(context);
    final raised = ZapTokens.elevatedFor(context);
    final opacity = enabled ? 1.0 : 0.5;

    return switch (variant) {
      ZapButtonVariant.primary => _ZapButtonColors(
          background: ZapTokens.signalBlue.withValues(alpha: opacity),
          foreground: Colors.white,
          border: null,
        ),
      ZapButtonVariant.secondary => _ZapButtonColors(
          background: raised.withValues(alpha: opacity),
          foreground: enabled ? text : muted,
          border: null,
        ),
      ZapButtonVariant.ghost => _ZapButtonColors(
          background: Colors.transparent,
          foreground: enabled ? text : muted,
          border: null,
        ),
      ZapButtonVariant.destructive => _ZapButtonColors(
          background: ZapTokens.signalRose.withValues(alpha: opacity),
          foreground: Colors.white,
          border: null,
        ),
    };
  }
}

part of 'app_button.dart';

enum AppButtonVariant { primary, secondary, ghost, destructive }

enum AppButtonSize {
  sm,
  md,
  lg;

  static const small = sm;
  static const medium = md;
  static const large = lg;
}

enum ButtonState { idle, success, error }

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
          background: AppTokens.signalBlue.withValues(alpha: opacity),
          foreground: Colors.white,
          border: null,
        ),
      AppButtonVariant.secondary => _ZapButtonColors(
          background: raised.withValues(alpha: opacity),
          foreground: enabled ? text : muted,
          border: Border.all(
            color: AppTokens.borderFor(context)
                .withValues(alpha: enabled ? 0.9 : 0.4),
            width: 1.0,
          ),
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

List<BoxShadow> _buildButtonShadows({
  required AppButtonVariant variant,
  required bool success,
  required bool error,
  required bool pressed,
}) {
  if (success) {
    return [
      BoxShadow(
        color: AppTokens.signalGreen.withValues(alpha: 0.36),
        blurRadius: 30,
        offset: Offset(0, pressed ? 2 : 8),
      ),
    ];
  }
  if (error) {
    return [
      BoxShadow(
        color: AppTokens.signalRose.withValues(alpha: 0.24),
        blurRadius: 24,
        offset: Offset(0, pressed ? 2 : 8),
      ),
    ];
  }
  return switch (variant) {
    AppButtonVariant.primary => [
        BoxShadow(
          color: AppTokens.signalBlue.withValues(alpha: 0.24),
          blurRadius: 24,
          offset: Offset(0, pressed ? 2 : 8),
        ),
      ],
    AppButtonVariant.secondary => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.12),
          blurRadius: 8,
          offset: Offset(0, pressed ? 1 : 2),
        ),
      ],
    AppButtonVariant.destructive => [
        BoxShadow(
          color: AppTokens.signalRose.withValues(alpha: 0.24),
          blurRadius: 24,
          offset: Offset(0, pressed ? 2 : 8),
        ),
      ],
    AppButtonVariant.ghost => const [],
  };
}

class _ButtonErrorShaker extends StatelessWidget {
  const _ButtonErrorShaker({
    required this.state,
    required this.child,
  });

  final ButtonState state;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final error = state == ButtonState.error;
    return TweenAnimationBuilder<double>(
      key: ValueKey<ButtonState>(state),
      tween: Tween(begin: 0, end: error ? 1 : 0),
      duration: AppMotion.verificationDuration,
      curve: Curves.easeOutCubic,
      builder: (context, shake, child) {
        final shakeOffset =
            error ? (1 - shake) * 5 * (shake < 0.5 ? 1 : -1) : 0.0;
        return Transform.translate(
          offset: Offset(shakeOffset, 0),
          child: child,
        );
      },
      child: child,
    );
  }
}


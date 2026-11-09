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
    final disabledText = AppTokens.tertiaryTextFor(context);
    final raised = AppTokens.elevatedFor(context);

    // Design spec: disabled buttons use a raised fill and tertiary label
    // rather than fading, so the label stays legible.
    if (!enabled) {
      return _ZapButtonColors(
        background:
            variant == AppButtonVariant.ghost ? Colors.transparent : raised,
        foreground: disabledText,
        border: null,
      );
    }

    return switch (variant) {
      AppButtonVariant.primary => const _ZapButtonColors(
          background: AppTokens.primaryDark,
          foreground: Colors.white,
          border: null,
        ),
      AppButtonVariant.secondary => _ZapButtonColors(
          background: AppTokens.cardFor(context),
          foreground: text,
          border: Border.all(color: AppTokens.borderFor(context)),
        ),
      AppButtonVariant.ghost => _ZapButtonColors(
          background: Colors.transparent,
          foreground: AppTokens.accentFor(context),
          border: null,
        ),
      AppButtonVariant.destructive => _ZapButtonColors(
          background: AppTokens.isDark(context)
              ? const Color(0xFFD92D20)
              : AppTokens.dangerStrong,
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
  // Design buttons are flat; depth comes from the hover/press overlay.
  return const [];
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

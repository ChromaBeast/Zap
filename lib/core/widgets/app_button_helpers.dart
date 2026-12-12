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
    final disabledText = AppTokens.mutedTextFor(context);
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

    final scheme = Theme.of(context).colorScheme;
    return switch (variant) {
      AppButtonVariant.primary => _ZapButtonColors(
          background: scheme.primary,
          foreground: scheme.onPrimary,
          border: null,
        ),
      // Outlined pill: no fill, label and outline in the secondary role
      // (Dark on light, Light on dark), AA on every surface.
      AppButtonVariant.secondary => _ZapButtonColors(
          background: Colors.transparent,
          foreground: scheme.secondary,
          border: Border.all(color: scheme.secondary),
        ),
      AppButtonVariant.ghost => _ZapButtonColors(
          background: Colors.transparent,
          // Same role as text buttons: AA on every surface, dialogs included.
          foreground: scheme.secondary,
          border: null,
        ),
      AppButtonVariant.destructive => _ZapButtonColors(
          background: scheme.error,
          foreground: scheme.onError,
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
  // M3 Expressive buttons are flat (no coloured glows); state is carried by
  // the fill colour and the hover/press state layer.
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

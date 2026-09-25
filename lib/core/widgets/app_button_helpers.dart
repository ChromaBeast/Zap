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

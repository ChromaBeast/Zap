import 'package:material_ui/material_ui.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_pressable.dart';
import 'package:zap/core/widgets/app_shake.dart';

part 'app_button_helpers.dart';
part 'app_button_shimmer.dart';

class AppButton extends StatefulWidget {
  final String label;
  final AppButtonVariant variant;
  final ButtonState state;
  final bool isLoading;
  final bool? loading;
  final VoidCallback? onTap;
  final bool fullWidth;
  final bool compact;
  final AppButtonSize? size;
  final IconData? icon;
  final String? semanticLabel;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final M3EButtonShape? shape;

  /// Primary buttons pair with a medium impact haptic before invoking `onTap`.
  const AppButton({
    super.key,
    required this.label,
    this.variant = AppButtonVariant.primary,
    this.state = ButtonState.idle,
    this.isLoading = false,
    this.loading,
    this.onTap,
    this.fullWidth = false,
    this.compact = false,
    this.size,
    this.icon,
    this.semanticLabel,
    this.foregroundColor,
    this.backgroundColor,
    this.shape,
  });

  @override
  State<AppButton> createState() => _ZapButtonState();
}

class _ZapButtonState extends State<AppButton> {
  bool get _loading => widget.loading ?? widget.isLoading;

  void _handleTap() {
    if (widget.onTap == null || _loading) return;
    if (widget.variant == AppButtonVariant.primary) {
      M3EHaptics.trigger(M3EHapticFeedback.medium);
    }
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null && !_loading;
    final size =
        widget.size ?? (widget.compact ? AppButtonSize.sm : AppButtonSize.md);
    final colors =
        _ZapButtonColors.resolve(context, widget.variant, enabled).copyWith(
      background: widget.backgroundColor,
      foreground: widget.foregroundColor,
    );

    Widget button = _ButtonErrorShaker(
      state: widget.state,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: AppCopy.translate(widget.semanticLabel ?? widget.label),
        // The visible label is already announced through [label].
        excludeSemantics: true,
        onTap: enabled ? _handleTap : null,
        child: AppPressable(
          onTap: enabled ? _handleTap : null,
          builder: (context,
                  {required hovered, required pressed, required focused}) =>
              _ButtonFace(
            size: size,
            colors: colors,
            enabled: enabled,
            hovered: hovered,
            pressed: pressed,
            focused: focused,
            shape: widget.shape,
            state: widget.state,
            fill: _fill,
            variant: widget.variant,
            fullWidth: widget.fullWidth,
            loading: _loading,
            label: widget.label,
            icon: widget.icon,
          ),
        ),
      ),
    );

    if (widget.fullWidth) {
      button = SizedBox(width: double.infinity, child: button);
    }

    return button;
  }

  /// Hover/press darken the fill (design "bg/hover" overlay).
  Color _fill(
    BuildContext context,
    _ZapButtonColors colors,
    bool enabled,
    bool hovered,
    bool pressed,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final background = switch (widget.state) {
      ButtonState.success => AppTokens.successFor(context),
      ButtonState.error => scheme.error,
      _ => colors.background,
    };
    final overlay = !enabled
        ? 0.0
        : pressed
            ? 0.10
            : hovered
                ? 0.05
                : 0.0;
    if (overlay == 0) return background;
    // Unfilled buttons (outlined, ghost) get a state layer in their label
    // colour, as in M3.
    if (background.a == 0) {
      return colors.foreground.withValues(alpha: overlay);
    }
    return Color.alphaBlend(
      (AppTokens.isDark(context) ? Colors.white : Colors.black)
          .withValues(alpha: overlay),
      background,
    );
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.size,
    required this.colors,
    required this.state,
    required this.fullWidth,
    required this.loading,
    required this.label,
    required this.icon,
  });

  final AppButtonSize size;
  final _ZapButtonColors colors;
  final ButtonState state;
  final bool fullWidth;
  final bool loading;
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final success = state == ButtonState.success;
    final error = state == ButtonState.error;
    final labelColor = success
        ? (AppTokens.isDark(context) ? const Color(0xFF003823) : Colors.white)
        : error
            ? Theme.of(context).colorScheme.onError
            : colors.foreground;
    return Stack(
      alignment: Alignment.center,
      children: [
        if (success) const Positioned.fill(child: _SuccessPulse()),
        Center(
          widthFactor: fullWidth ? 1 : null,
          child: AnimatedSwitcher(
            duration: AppMotion.quick,
            child: loading
                ? _ButtonShimmer(color: colors.foreground)
                : _ButtonLabel(
                    label: AppCopy.translate(label),
                    icon: icon,
                    color: labelColor,
                    small: size == AppButtonSize.sm,
                  ),
          ),
        ),
      ],
    );
  }
}

class _ButtonFace extends StatelessWidget {
  const _ButtonFace({
    required this.size,
    required this.colors,
    required this.enabled,
    required this.hovered,
    required this.pressed,
    required this.focused,
    required this.shape,
    required this.state,
    required this.fill,
    required this.variant,
    required this.fullWidth,
    required this.loading,
    required this.label,
    required this.icon,
  });

  final AppButtonSize size;
  final _ZapButtonColors colors;
  final bool enabled;
  final bool hovered;
  final bool pressed;
  final bool focused;
  final M3EButtonShape? shape;
  final ButtonState state;
  final Color Function(BuildContext, _ZapButtonColors, bool, bool, bool) fill;
  final AppButtonVariant variant;
  final bool fullWidth;
  final bool loading;
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    // M3 Expressive: compact 40px, regular 52px, large 56px; round by default.
    final minimumHeight = switch (size) {
      AppButtonSize.sm => 40.0,
      AppButtonSize.md => 52.0,
      AppButtonSize.lg => 56.0,
    };
    final horizontalPadding = switch (size) {
      AppButtonSize.sm => 14.0,
      AppButtonSize.md => AppTokens.space20,
      AppButtonSize.lg => AppTokens.space24,
    };
    final radius = switch (shape) {
      M3EButtonShape.round || null => minimumHeight / 2,
      M3EButtonShape.square =>
        size == AppButtonSize.sm ? AppTokens.r12 : AppTokens.r16,
    };
    final scheme = Theme.of(context).colorScheme;
    final success = state == ButtonState.success;
    final error = state == ButtonState.error;
    // M3 focus indicator: 2px ring in the secondary role.
    final ring = focused
        ? BoxShadow(color: scheme.secondary, blurRadius: 0, spreadRadius: 2)
        : null;
    // Fitts's law: the compact 40px face sits in a 48px tap area, so the
    // target is never smaller than a fingertip even when the button looks it.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48.0),
      child: Center(
        heightFactor: 1.0,
        child: AnimatedSlide(
          offset: Offset.zero,
          duration: M3EMotion.short3,
          curve: M3EMotion.standard,
          child: AnimatedScale(
            scale: pressed ? 0.98 : 1.0,
            duration: M3EMotion.short3,
            curve: AppMotion.spring,
            child: AnimatedContainer(
              duration: M3EMotion.short3,
              curve: M3EMotion.standard,
              constraints: BoxConstraints(
                minWidth: size == AppButtonSize.sm ? 64 : 88,
                minHeight: minimumHeight,
              ),
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              decoration: BoxDecoration(
                color: fill(context, colors, enabled, hovered, pressed),
                borderRadius: BorderRadius.circular(radius),
                border: colors.border,
                boxShadow: [
                  if (enabled)
                    ..._buildButtonShadows(
                      variant: variant,
                      success: success,
                      error: error,
                      pressed: pressed,
                    ),
                  if (ring != null) ring,
                ],
              ),
              child: _ButtonContent(
                size: size,
                colors: colors,
                state: state,
                fullWidth: fullWidth,
                loading: loading,
                label: label,
                icon: icon,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

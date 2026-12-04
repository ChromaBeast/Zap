import 'package:material_ui/material_ui.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_pressable.dart';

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
    final resolvedSize =
        widget.size ?? (widget.compact ? AppButtonSize.sm : AppButtonSize.md);
    final resolvedColors = _ZapButtonColors.resolve(
      context,
      widget.variant,
      enabled,
    );
    final colors = resolvedColors.copyWith(
      background: widget.backgroundColor,
      foreground: widget.foregroundColor,
    );
    // M3 Expressive: compact 40px, regular 52px, large 56px; round by default.
    final minimumHeight = switch (resolvedSize) {
      AppButtonSize.sm => 40.0,
      AppButtonSize.md => 52.0,
      AppButtonSize.lg => 56.0,
    };
    final horizontalPadding = switch (resolvedSize) {
      AppButtonSize.sm => 14.0,
      AppButtonSize.md => AppTokens.space20,
      AppButtonSize.lg => AppTokens.space24,
    };
    final radius = switch (widget.shape) {
      M3EButtonShape.round || null => minimumHeight / 2,
      M3EButtonShape.square =>
        resolvedSize == AppButtonSize.sm ? AppTokens.r12 : AppTokens.r16,
    };
    final scheme = Theme.of(context).colorScheme;
    final success = widget.state == ButtonState.success;
    final error = widget.state == ButtonState.error;
    final stateBackground = success
        ? AppTokens.successFor(context)
        : error
            ? scheme.error
            : colors.background;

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
              {required hovered, required pressed, required focused}) {
            // M3 focus indicator: 2px ring in the secondary role.
            final ring = focused
                ? BoxShadow(
                    color: scheme.secondary,
                    blurRadius: 0,
                    spreadRadius: 2,
                  )
                : null;
            // Hover/press darken the fill (design "bg/hover" overlay).
            final overlay = !enabled
                ? 0.0
                : pressed
                    ? 0.10
                    : hovered
                        ? 0.05
                        : 0.0;
            final fill = overlay == 0 || stateBackground.a == 0
                ? stateBackground
                : Color.alphaBlend(
                    (AppTokens.isDark(context) ? Colors.white : Colors.black)
                        .withValues(alpha: overlay),
                    stateBackground);
            return ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40.0),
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
                        minWidth: resolvedSize == AppButtonSize.sm ? 64 : 88,
                        minHeight: minimumHeight,
                      ),
                      padding:
                          EdgeInsets.symmetric(horizontal: horizontalPadding),
                      decoration: BoxDecoration(
                        color: fill,
                        borderRadius: BorderRadius.circular(radius),
                        border: colors.border,
                        boxShadow: [
                          if (enabled)
                            ..._buildButtonShadows(
                              variant: widget.variant,
                              success: success,
                              error: error,
                              pressed: pressed,
                            ),
                          if (ring != null) ring,
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (success)
                            const Positioned.fill(child: _SuccessPulse()),
                          Center(
                            widthFactor: widget.fullWidth ? 1 : null,
                            child: AnimatedSwitcher(
                              duration: AppMotion.quick,
                              child: _loading
                                  ? _ButtonShimmer(color: colors.foreground)
                                  : _ButtonLabel(
                                      label: AppCopy.translate(widget.label),
                                      icon: widget.icon,
                                      color: success
                                          ? (AppTokens.isDark(context)
                                              ? const Color(0xFF003823)
                                              : Colors.white)
                                          : error
                                              ? scheme.onError
                                              : colors.foreground,
                                      small: resolvedSize == AppButtonSize.sm,
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );

    if (widget.fullWidth) {
      button = SizedBox(width: double.infinity, child: button);
    }

    return button;
  }
}

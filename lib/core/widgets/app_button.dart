import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';

part 'app_button_helpers.dart';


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
  });

  @override
  State<AppButton> createState() => _ZapButtonState();
}

class _ZapButtonState extends State<AppButton> {
  bool _pressed = false;
  bool _hovered = false;

  bool get _loading => widget.loading ?? widget.isLoading;

  void _setPressed(bool value) {
    if (widget.onTap == null || _loading || _pressed == value) return;
    setState(() => _pressed = value);
  }

  void _handleTap() {
    if (widget.onTap == null || _loading) return;
    if (widget.variant == AppButtonVariant.primary) {
      HapticFeedback.mediumImpact();
    }
    widget.onTap!();
  }

  void _setHovered(bool value) {
    if (widget.onTap == null || _loading || _hovered == value) return;
    setState(() => _hovered = value);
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
    final minimumHeight = switch (resolvedSize) {
      AppButtonSize.sm => 40.0,
      AppButtonSize.md => 48.0,
      AppButtonSize.lg => 56.0,
    };
    final horizontalPadding = switch (resolvedSize) {
      AppButtonSize.sm => AppTokens.space16,
      AppButtonSize.md => AppTokens.space24,
      AppButtonSize.lg => AppTokens.space32,
    };
    final radius = widget.compact || resolvedSize == AppButtonSize.sm
        ? AppTokens.r12
        : AppTokens.r16;
    final lift = _pressed
        ? 2.0
        : _hovered
            ? -4.0
            : 0.0;
    final visualScale = _pressed ? 0.98 : 1.0;
    final success = widget.state == ButtonState.success;
    final error = widget.state == ButtonState.error;
    final stateBackground = success
        ? AppTokens.signalGreen
        : error
            ? AppTokens.signalRose
            : colors.background;

    Widget button = TweenAnimationBuilder<double>(
      key: ValueKey<ButtonState>(widget.state),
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
      child: Semantics(
        button: true,
        enabled: enabled,
        label: widget.semanticLabel ?? widget.label,
        child: MouseRegion(
          onEnter: (_) => _setHovered(true),
          onExit: (_) => _setHovered(false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => _setPressed(true),
            onTapUp: (_) => _setPressed(false),
            onTapCancel: () => _setPressed(false),
            onTap: enabled ? _handleTap : null,
            child: AnimatedSlide(
              offset: Offset(0, lift / minimumHeight),
              duration: AppMotion.hoverDuration,
              curve: AppMotion.ease,
              child: AnimatedScale(
                scale: visualScale,
                duration: AppMotion.hoverDuration,
                curve: AppMotion.spring,
                child: AnimatedContainer(
                  duration: AppMotion.hoverDuration,
                  curve: AppMotion.ease,
                  constraints: BoxConstraints(
                    minWidth: resolvedSize == AppButtonSize.sm ? 64 : 88,
                    minHeight: minimumHeight,
                  ),
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  decoration: BoxDecoration(
                    color: stateBackground,
                    borderRadius: BorderRadius.circular(radius),
                    border: colors.border,
                    boxShadow: [
                      if (enabled)
                        BoxShadow(
                          color: (success
                                  ? AppTokens.signalGreen
                                  : error
                                      ? AppTokens.signalRose
                                      : AppTokens.signalBlue)
                              .withValues(alpha: success ? 0.36 : 0.24),
                          blurRadius: success ? 30 : 24,
                          offset: Offset(0, _pressed ? 2 : 8),
                        ),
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
                                  label: widget.label,
                                  icon: widget.icon,
                                  color: success || error
                                      ? Colors.white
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
        ),
      ),
    );

    if (widget.fullWidth) {
      button = SizedBox(width: double.infinity, child: button);
    }

    return button;
  }
}


import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';

part 'zap_button_helpers.dart';


class ZapButton extends StatefulWidget {
  final String label;
  final ZapButtonVariant variant;
  final ButtonState state;
  final bool isLoading;
  final bool? loading;
  final VoidCallback? onTap;
  final bool fullWidth;
  final bool compact;
  final ZapButtonSize? size;
  final IconData? icon;
  final String? semanticLabel;
  final Color? foregroundColor;
  final Color? backgroundColor;

  /// Primary buttons pair with a medium impact haptic before invoking `onTap`.
  const ZapButton({
    super.key,
    required this.label,
    this.variant = ZapButtonVariant.primary,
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
  State<ZapButton> createState() => _ZapButtonState();
}

class _ZapButtonState extends State<ZapButton> {
  bool _pressed = false;
  bool _hovered = false;

  bool get _loading => widget.loading ?? widget.isLoading;

  void _setPressed(bool value) {
    if (widget.onTap == null || _loading || _pressed == value) return;
    setState(() => _pressed = value);
  }

  void _handleTap() {
    if (widget.onTap == null || _loading) return;
    if (widget.variant == ZapButtonVariant.primary) {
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
        widget.size ?? (widget.compact ? ZapButtonSize.sm : ZapButtonSize.md);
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
      ZapButtonSize.sm => 40.0,
      ZapButtonSize.md => 48.0,
      ZapButtonSize.lg => 56.0,
    };
    final horizontalPadding = switch (resolvedSize) {
      ZapButtonSize.sm => ZapTokens.space16,
      ZapButtonSize.md => ZapTokens.space24,
      ZapButtonSize.lg => ZapTokens.space32,
    };
    final radius = widget.compact || resolvedSize == ZapButtonSize.sm
        ? ZapTokens.r12
        : ZapTokens.r16;
    final lift = _pressed
        ? 2.0
        : _hovered
            ? -4.0
            : 0.0;
    final visualScale = _pressed ? 0.98 : 1.0;
    final success = widget.state == ButtonState.success;
    final error = widget.state == ButtonState.error;
    final stateBackground = success
        ? ZapTokens.signalGreen
        : error
            ? ZapTokens.signalRose
            : colors.background;

    Widget button = TweenAnimationBuilder<double>(
      key: ValueKey<ButtonState>(widget.state),
      tween: Tween(begin: 0, end: error ? 1 : 0),
      duration: ZapMotion.verificationDuration,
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
              duration: ZapMotion.hoverDuration,
              curve: ZapMotion.ease,
              child: AnimatedScale(
                scale: visualScale,
                duration: ZapMotion.hoverDuration,
                curve: ZapMotion.spring,
                child: AnimatedContainer(
                  duration: ZapMotion.hoverDuration,
                  curve: ZapMotion.ease,
                  constraints: BoxConstraints(
                    minWidth: resolvedSize == ZapButtonSize.sm ? 64 : 88,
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
                                  ? ZapTokens.signalGreen
                                  : error
                                      ? ZapTokens.signalRose
                                      : ZapTokens.signalBlue)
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
                          duration: ZapMotion.quick,
                          child: _loading
                              ? _ButtonShimmer(color: colors.foreground)
                              : _ButtonLabel(
                                  label: widget.label,
                                  icon: widget.icon,
                                  color: success || error
                                      ? Colors.white
                                      : colors.foreground,
                                  small: resolvedSize == ZapButtonSize.sm,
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


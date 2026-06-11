import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';

enum ZapButtonVariant { primary, secondary, ghost, destructive }

enum ZapButtonSize { sm, md, lg }

enum ButtonState { idle, success, error }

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

class _SuccessPulse extends StatelessWidget {
  const _SuccessPulse();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: const ValueKey('success-pulse'),
      tween: Tween(begin: 0, end: 1),
      duration: ZapMotion.verificationDuration,
      curve: ZapMotion.spring,
      builder: (context, value, _) {
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ZapTokens.r16),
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
          const SizedBox(width: ZapTokens.space8),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ZapTokens.label.copyWith(
              color: color,
              fontSize: small ? 12 : 13,
            ),
          ),
        ),
      ],
    );
  }
}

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

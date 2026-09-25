import 'package:flutter/material.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Circular icon button with optional badge powered by expressive motion and haptics.
class AppIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final int badgeCount;
  final bool showBadgeDot;
  final double size;
  final bool glow;
  final Color? color;
  final Color? backgroundColor;
  final double? iconSize;
  final String? semanticLabel;

  const AppIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.tooltip,
    this.semanticLabel,
    this.badgeCount = 0,
    this.showBadgeDot = false,
    this.size = 44,
    this.glow = false,
    this.color,
    this.backgroundColor,
    this.iconSize,
  });

  @override
  State<AppIconButton> createState() => _ZapIconButtonState();
}

class _ZapIconButtonState extends State<AppIconButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null || _pressed == value) return;
    if (value) {
      M3EHaptics.trigger(M3EHapticFeedback.light);
    }
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final button = Semantics(
      button: true,
      label: widget.tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.92 : 1,
          duration: M3EMotion.short3,
          curve: AppMotion.spring,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: widget.backgroundColor ??
                  AppTokens.elevatedFor(context).withValues(alpha: 0.92),
              shape: BoxShape.circle,
              boxShadow: widget.glow
                  ? AppTokens.glow(Theme.of(context).colorScheme.primary, 18)
                  : AppTokens.shadowSm,
            ),
            child: Icon(
              widget.icon,
              size: widget.iconSize ?? 20,
              color: widget.color ?? AppTokens.textFor(context),
            ),
          ),
        ),
      ),
    );

    final showBadge = widget.showBadgeDot || widget.badgeCount > 0;
    Widget result = showBadge
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              button,
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  constraints:
                      const BoxConstraints(minWidth: 10, minHeight: 10),
                  padding: widget.badgeCount > 0
                      ? const EdgeInsets.symmetric(horizontal: 4)
                      : EdgeInsets.zero,
                  decoration: BoxDecoration(
                    color: AppTokens.signalRose,
                    shape: BoxShape.circle,
                    boxShadow: AppTokens.glow(AppTokens.signalRose, 10),
                  ),
                  child: widget.badgeCount > 0
                      ? Center(
                          child: Text(
                            widget.badgeCount > 99
                                ? '99+'
                                : '${widget.badgeCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      : null,
                ),
              ),
            ],
          )
        : button;

    final effectiveLabel = widget.semanticLabel ?? widget.tooltip;
    if (effectiveLabel != null) {
      result = Semantics(
        label: effectiveLabel,
        button: true,
        enabled: widget.onTap != null,
        child: result,
      );
    }

    if (widget.tooltip != null) {
      result = Tooltip(message: widget.tooltip!, child: result);
    }

    return Padding(
      padding: const EdgeInsets.all(AppTokens.space4),
      child: result,
    );
  }
}

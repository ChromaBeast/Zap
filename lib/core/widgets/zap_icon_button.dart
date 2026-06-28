import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';

/// Circular icon button with optional badge.
class ZapIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final int badgeCount;
  final bool showBadgeDot;
  final double size;
  final bool glow;

  const ZapIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.tooltip,
    this.badgeCount = 0,
    this.showBadgeDot = false,
    this.size = 44,
    this.glow = false,
  });

  @override
  State<ZapIconButton> createState() => _ZapIconButtonState();
}

class _ZapIconButtonState extends State<ZapIconButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null || _pressed == value) return;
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
          scale: _pressed ? 0.94 : 1,
          duration: ZapMotion.quick,
          curve: ZapMotion.spring,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: ZapTokens.elevatedFor(context).withValues(alpha: 0.92),
              shape: BoxShape.circle,
              boxShadow: widget.glow
                  ? ZapTokens.glow(Theme.of(context).colorScheme.primary, 18)
                  : ZapTokens.shadowSm,
            ),
            child: Icon(
              widget.icon,
              size: 20,
              color: ZapTokens.textFor(context),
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
                    color: ZapTokens.signalRose,
                    shape: BoxShape.circle,
                    boxShadow: ZapTokens.glow(ZapTokens.signalRose, 10),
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

    if (widget.tooltip != null) {
      result = Tooltip(message: widget.tooltip!, child: result);
    }

    return Padding(
      padding: const EdgeInsets.all(ZapTokens.space4),
      child: result,
    );
  }
}

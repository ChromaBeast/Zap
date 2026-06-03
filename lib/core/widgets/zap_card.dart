import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ZapCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final double? borderRadius;
  final Color? glow;
  final bool elevated;
  final String? semanticLabel;

  const ZapCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.color,
    this.borderColor,
    this.borderRadius,
    this.glow,
    this.elevated = false,
    this.semanticLabel,
  });

  @override
  State<ZapCard> createState() => _ZapCardState();
}

class _ZapCardState extends State<ZapCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.borderRadius ?? ZapTokens.r16);
    final fill = widget.color ??
        (widget.elevated
            ? ZapTokens.elevatedFor(context)
            : ZapTokens.cardFor(context));
    final shadow = widget.elevated ? ZapTokens.shadowMd : ZapTokens.shadowSm;

    Widget card = AnimatedScale(
      scale: _pressed ? 0.97 : 1,
      curve: ZapMotion.spring,
      duration: ZapMotion.quick,
      child: AnimatedContainer(
        duration: ZapMotion.normal,
        curve: ZapMotion.ease,
        padding: widget.padding ?? const EdgeInsets.all(ZapTokens.space16),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: radius,
          border: widget.borderColor == null
              ? null
              : Border.all(color: widget.borderColor!),
          boxShadow: [
            ...shadow,
            if (widget.glow != null)
              BoxShadow(
                color: widget.glow!.withValues(alpha: 0.20),
                blurRadius: 34,
                spreadRadius: -2,
              ),
          ],
          gradient: widget.glow == null
              ? null
              : RadialGradient(
                  center: const Alignment(0, -0.15),
                  radius: 1.2,
                  colors: [
                    widget.glow!.withValues(alpha: 0.16),
                    fill,
                  ],
                ),
        ),
        child: widget.child,
      ),
    );

    if (widget.onTap != null) {
      card = Semantics(
        button: true,
        label: widget.semanticLabel,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: widget.onTap,
          child: card,
        ),
      );
    }

    return Padding(
      padding: widget.margin ?? EdgeInsets.zero,
      child: card,
    );
  }
}

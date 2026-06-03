import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ZapListTile extends StatefulWidget {
  final Widget? leading;
  final String? title;
  final Widget? titleWidget;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;
  final Color? titleColor;

  const ZapListTile({
    super.key,
    this.leading,
    this.title,
    this.titleWidget,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showDivider = false,
    this.titleColor,
  }) : assert(
          title != null || titleWidget != null,
          'Either title or titleWidget must be provided',
        );

  @override
  State<ZapListTile> createState() => _ZapListTileState();
}

class _ZapListTileState extends State<ZapListTile> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    Widget content = AnimatedScale(
      scale: _pressed ? 0.98 : 1,
      duration: ZapMotion.quick,
      curve: ZapMotion.spring,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: ZapTokens.space12,
          horizontal: ZapTokens.space16,
        ),
        child: Row(
          children: [
            if (widget.leading != null) ...[
              widget.leading!,
              const SizedBox(width: ZapTokens.space16),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  widget.titleWidget ??
                      Text(
                        widget.title ?? '',
                        style: ZapTokens.titleMd.copyWith(
                          color:
                              widget.titleColor ?? ZapTokens.textFor(context),
                        ),
                      ),
                  if (widget.subtitle != null) ...[
                    const SizedBox(height: ZapTokens.space4),
                    Text(
                      widget.subtitle!,
                      style: ZapTokens.bodyMd.copyWith(
                        color: ZapTokens.mutedTextFor(context),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (widget.trailing != null) ...[
              const SizedBox(width: ZapTokens.space16),
              widget.trailing!,
            ],
          ],
        ),
      ),
    );

    if (widget.onTap != null) {
      content = Semantics(
        button: true,
        label: widget.title,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: widget.onTap,
          child: content,
        ),
      );
    }

    if (!widget.showDivider) return content;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        content,
        Padding(
          padding: EdgeInsets.only(
            left:
                widget.leading != null ? ZapTokens.space64 : ZapTokens.space16,
            right: ZapTokens.space16,
          ),
          child: Container(
            height: 1,
            color: ZapTokens.elevatedFor(context).withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

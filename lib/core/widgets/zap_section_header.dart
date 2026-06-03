import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ZapSectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final String? action;
  final VoidCallback? onAction;
  final bool dim;
  final Color? color;

  const ZapSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.action,
    this.onAction,
    this.dim = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedAction = actionLabel ?? action;
    final textColor = color ?? ZapTokens.textFor(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ZapTokens.space16,
        vertical: ZapTokens.space8,
      ),
      child: Opacity(
        opacity: dim ? 0.4 : 1,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title.toUpperCase(),
              style: ZapTokens.label.copyWith(color: textColor),
            ),
            if (resolvedAction != null && onAction != null)
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  resolvedAction,
                  style: ZapTokens.label.copyWith(color: ZapTokens.signalBlue),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

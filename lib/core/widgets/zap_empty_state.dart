import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_button.dart';

class ZapEmptyState extends StatelessWidget {
  final Widget? icon;
  final IconData? iconData;
  final String? headline;
  final String? subtext;
  final String? title;
  final String? subtitle;
  final Widget? action;
  final String? actionLabel;
  final VoidCallback? onAction;

  const ZapEmptyState({
    super.key,
    this.icon,
    this.iconData,
    this.headline,
    this.subtext,
    this.title,
    this.subtitle,
    this.action,
    this.actionLabel,
    this.onAction,
  }) : assert(
          headline != null || title != null,
          'Provide headline or title.',
        );

  @override
  Widget build(BuildContext context) {
    Widget? iconWidget = icon;
    final resolvedTitle = headline ?? title ?? '';
    final resolvedSubtitle = subtext ?? subtitle ?? '';
    if (iconWidget == null && iconData != null) {
      final primaryColor = Theme.of(context).colorScheme.primary;
      iconWidget = Container(
        padding: const EdgeInsets.all(ZapTokens.space24),
        decoration: BoxDecoration(
          color: ZapTokens.elevatedFor(context),
          shape: BoxShape.circle,
          boxShadow: ZapTokens.glow(primaryColor, 18),
        ),
        child: Icon(
          iconData,
          size: 48,
          color: primaryColor,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ZapTokens.space32,
        vertical: ZapTokens.space48,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (iconWidget != null) ...[
              iconWidget,
              const SizedBox(height: ZapTokens.space24),
            ],
            Text(
              resolvedTitle,
              style: ZapTokens.titleLg.copyWith(
                color: ZapTokens.textFor(context),
              ),
              textAlign: TextAlign.center,
            ),
            if (resolvedSubtitle.isNotEmpty) ...[
              const SizedBox(height: ZapTokens.space8),
              Text(
                resolvedSubtitle,
                style: ZapTokens.body.copyWith(
                  color: ZapTokens.mutedTextFor(context),
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: ZapTokens.space32),
              action!,
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: ZapTokens.space32),
              ZapButton(
                label: actionLabel!,
                onTap: onAction,
                variant: ZapButtonVariant.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

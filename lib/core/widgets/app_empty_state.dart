import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_button.dart';

class AppEmptyState extends StatelessWidget {
  final Widget? icon;
  final IconData? iconData;
  final String? headline;
  final String? subtext;
  final String? title;
  final String? subtitle;
  final Widget? action;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AppEmptyState({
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
        padding: const EdgeInsets.all(AppTokens.space24),
        decoration: BoxDecoration(
          color: AppTokens.elevatedFor(context),
          shape: BoxShape.circle,
          boxShadow: AppTokens.glow(primaryColor, 18),
        ),
        child: Icon(
          iconData,
          size: 48,
          color: primaryColor,
        ),
      );
    }

    return LayoutBuilder(builder: (context, constraints) {
      return SingleChildScrollView(
        primary: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.hasBoundedHeight ? constraints.maxHeight : 0,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space32,
              vertical: AppTokens.space48,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (iconWidget != null) ...[
                    iconWidget,
                    const SizedBox(height: AppTokens.space24),
                  ],
                  Text(
                    resolvedTitle,
                    style: AppTokens.titleLg.copyWith(
                      color: AppTokens.textFor(context),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (resolvedSubtitle.isNotEmpty) ...[
                    const SizedBox(height: AppTokens.space8),
                    Text(
                      resolvedSubtitle,
                      style: AppTokens.body.copyWith(
                        color: AppTokens.mutedTextFor(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (action != null) ...[
                    const SizedBox(height: AppTokens.space32),
                    action!,
                  ],
                  if (actionLabel != null && onAction != null) ...[
                    const SizedBox(height: AppTokens.space32),
                    AppButton(
                      label: actionLabel!,
                      onTap: onAction,
                      variant: AppButtonVariant.primary,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

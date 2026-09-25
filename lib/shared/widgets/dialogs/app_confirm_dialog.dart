import 'package:flutter/material.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/widgets/dialogs/app_dialog.dart';

class AppConfirmDialog extends StatelessWidget {
  final Widget? title;
  final String? titleText;
  final Widget? content;
  final String? contentText;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final bool primaryFilled;
  final bool primaryDestructive;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final Widget? primaryAction;
  final Widget? secondaryAction;

  const AppConfirmDialog({
    super.key,
    this.title,
    this.titleText,
    this.content,
    this.contentText,
    this.primaryLabel,
    this.onPrimary,
    this.primaryFilled = true,
    this.primaryDestructive = false,
    this.secondaryLabel,
    this.onSecondary,
    this.primaryAction,
    this.secondaryAction,
  })  : assert(title == null || titleText == null),
        assert(content == null || contentText == null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final actions = <Widget>[];

    if (secondaryAction != null) {
      actions.add(secondaryAction!);
    } else if (secondaryLabel != null && onSecondary != null) {
      actions.add(
        OutlinedButton(
          onPressed: onSecondary,
          style: OutlinedButton.styleFrom(
            backgroundColor: theme.brightness == Brightness.dark
                ? AppTokens.raisedDark
                : AppTokens.raised,
            foregroundColor: theme.colorScheme.onSurface,
            side: BorderSide(
              color: theme.brightness == Brightness.dark
                  ? AppTokens.border
                  : AppTokens.lightBorder,
              width: 1.0,
            ),
            elevation: 0.5,
            shadowColor: Colors.black.withValues(alpha: 0.12),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            textStyle: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Text(secondaryLabel!),
        ),
      );
    }

    if (primaryAction != null) {
      actions.add(primaryAction!);
    } else if (primaryLabel != null && onPrimary != null) {
      if (primaryFilled) {
        actions.add(
          FilledButton(
            onPressed: onPrimary,
            style: FilledButton.styleFrom(
              backgroundColor: primaryDestructive
                  ? AppTheme.errorColor
                  : AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              textStyle: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Text(primaryLabel!),
          ),
        );
      } else {
        final color =
            primaryDestructive ? AppTheme.errorColor : AppTheme.primaryColor;
        actions.add(
          TextButton(
            onPressed: onPrimary,
            style: TextButton.styleFrom(
              foregroundColor: color,
              backgroundColor: color.withValues(alpha: 0.08),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              textStyle: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Text(primaryLabel!),
          ),
        );
      }
    }

    return AppDialog(
      title: title,
      titleText: titleText,
      content: content,
      contentText: contentText,
      actions: actions.isEmpty ? null : actions,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/shared/widgets/dialogs/app_dialog.dart';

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
            foregroundColor:
                theme.colorScheme.onSurface.withValues(alpha: 0.78),
            side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.92)),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            textStyle: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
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
                fontWeight: FontWeight.w800,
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
                fontWeight: FontWeight.w800,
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

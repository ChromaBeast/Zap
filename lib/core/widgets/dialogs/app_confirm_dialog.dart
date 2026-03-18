import 'package:flutter/material.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/widgets/dialogs/app_dialog.dart';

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
  })  : assert(title == null || titleText == null,
            'Cannot provide both title and titleText'),
        assert(content == null || contentText == null,
            'Cannot provide both content and contentText');

  @override
  Widget build(BuildContext context) {
    final actions = <Widget>[];

    if (secondaryAction != null) {
      actions.add(secondaryAction!);
    } else if (secondaryLabel != null && onSecondary != null) {
      actions.add(TextButton(
        onPressed: onSecondary,
        child: Text(secondaryLabel!),
      ));
    }

    if (primaryAction != null) {
      actions.add(primaryAction!);
    } else if (primaryLabel != null && onPrimary != null) {
      if (primaryFilled) {
        actions.add(ElevatedButton(
          onPressed: onPrimary,
          style: primaryDestructive
              ? ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.errorColor,
                  foregroundColor: Colors.white,
                )
              : null,
          child: Text(primaryLabel!),
        ));
      } else {
        actions.add(TextButton(
          onPressed: onPrimary,
          child: Text(
            primaryLabel!,
            style: primaryDestructive
                ? const TextStyle(color: AppTheme.errorColor)
                : null,
          ),
        ));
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


import 'package:flutter/material.dart';
import 'package:zap/core/widgets/widgets.dart';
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
    final actions = <Widget>[];

    if (secondaryAction != null) {
      actions.add(secondaryAction!);
    } else if (secondaryLabel != null && onSecondary != null) {
      actions.add(
        AppButton(
          onTap: onSecondary,
          label: secondaryLabel!,
          variant: AppButtonVariant.secondary,
        ),
      );
    }

    if (primaryAction != null) {
      actions.add(primaryAction!);
    } else if (primaryLabel != null && onPrimary != null) {
      actions.add(
        AppButton(
          onTap: onPrimary,
          label: primaryLabel!,
          variant: primaryDestructive
              ? AppButtonVariant.destructive
              : primaryFilled
                  ? AppButtonVariant.primary
                  : AppButtonVariant.ghost,
        ),
      );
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

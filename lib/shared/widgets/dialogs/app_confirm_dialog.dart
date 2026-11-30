import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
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

  /// Optional badge icon; its colour follows [primaryDestructive].
  final IconData? icon;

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
    this.icon,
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

    final danger = AppTokens.dangerFor(context);
    final accent = AppTokens.accentFor(context);
    final tone = primaryDestructive ? danger : accent;
    return AppDialog(
      icon: icon == null
          ? null
          : Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tone.withValues(alpha: 0.12),
              ),
              child: Icon(icon, size: 22, color: tone),
            ),
      title: title,
      titleText: titleText,
      content: content,
      contentText: contentText,
      actions: actions.isEmpty ? null : actions,
    );
  }
}

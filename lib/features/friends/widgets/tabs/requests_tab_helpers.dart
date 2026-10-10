import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';

Future<void> confirmBulkAction(
  BuildContext context, {
  required String title,
  required String message,
  required Future<void> Function() action,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AppConfirmDialog(
      titleText: title,
      contentText: message,
      primaryLabel: AppCopy.text('uia183c9ef'),
      onPrimary: () => Navigator.of(context).pop(true),
      secondaryLabel: AppCopy.text('ui35afca3b'),
      onSecondary: () => Navigator.of(context).pop(false),
    ),
  );
  if (confirmed == true) {
    await action();
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final Widget? trailing;

  const SectionHeader({
    super.key,
    required this.title,
    required this.count,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: theme.dividerColor.withValues(alpha: 0.75),
            ),
          ),
          child: Text(
            '$count',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );
  }
}

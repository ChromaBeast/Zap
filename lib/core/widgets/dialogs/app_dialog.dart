import 'package:flutter/material.dart';

class AppDialog extends StatelessWidget {
  final Widget? title;
  final String? titleText;
  final Widget? content;
  final String? contentText;
  final List<Widget>? actions;
  final EdgeInsetsGeometry? contentPadding;
  final EdgeInsetsGeometry? titlePadding;
  final EdgeInsetsGeometry? actionsPadding;
  final MainAxisAlignment? actionsAlignment;

  const AppDialog({
    super.key,
    this.title,
    this.titleText,
    this.content,
    this.contentText,
    this.actions,
    this.contentPadding,
    this.titlePadding,
    this.actionsPadding,
    this.actionsAlignment,
  })  : assert(title == null || titleText == null,
            'Cannot provide both title and titleText'),
        assert(content == null || contentText == null,
            'Cannot provide both content and contentText');

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;

    return AlertDialog(
      elevation: 0,
      backgroundColor: cardColor,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Minimal rounded corners
      title: title ??
          (titleText != null
              ? Text(
                  titleText!,
                  style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: textColor),
                )
              : null),
      content: content ??
          (contentText != null
              ? Text(
                  contentText!,
                  style: TextStyle(fontSize: 16, height: 1.4, color: textColor.withValues(alpha: 0.8)),
                )
              : null),
      actions: actions,
      contentPadding: contentPadding ??
          (content != null || contentText != null
              ? const EdgeInsets.fromLTRB(24.0, 16.0, 24.0, 8.0)
              : const EdgeInsets.fromLTRB(24.0, 20.0, 24.0, 8.0)),
      titlePadding: titlePadding ?? const EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 0),
      actionsPadding: actionsPadding ?? const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
      actionsAlignment: actionsAlignment ?? MainAxisAlignment.end,
    );
  }
}

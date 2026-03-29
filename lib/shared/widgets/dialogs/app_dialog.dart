import 'package:flutter/material.dart';
import 'package:unishare_app/app/theme/app_theme.dart';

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
  })  : assert(title == null || titleText == null),
        assert(content == null || contentText == null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveTitlePadding =
        titlePadding ?? const EdgeInsets.fromLTRB(26, 18, 26, 0);
    final effectiveContentPadding =
        contentPadding ?? const EdgeInsets.fromLTRB(26, 16, 26, 0);
    final effectiveActionsPadding =
        actionsPadding ?? const EdgeInsets.fromLTRB(18, 22, 18, 18);
    final titleWidget = title ??
        (titleText != null
            ? Text(
                titleText!,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              )
            : null);
    final contentWidget = content ??
        (contentText != null
            ? Text(
                contentText!,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.78),
                  height: 1.45,
                ),
              )
            : null);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Container(
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(30),
            border:
                Border.all(color: theme.dividerColor.withValues(alpha: 0.82)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 32,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 18),
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              if (titleWidget != null)
                Padding(
                  padding: effectiveTitlePadding,
                  child: titleWidget,
                ),
              if (contentWidget != null)
                Flexible(
                  fit: FlexFit.loose,
                  child: Padding(
                    padding: effectiveContentPadding,
                    child: content == null
                        ? SingleChildScrollView(child: contentWidget)
                        : contentWidget,
                  ),
                ),
              if (actions != null && actions!.isNotEmpty)
                Padding(
                  padding: effectiveActionsPadding,
                  child: Wrap(
                    alignment: _wrapAlignment(
                        actionsAlignment ?? MainAxisAlignment.end),
                    spacing: 12,
                    runSpacing: 12,
                    children: actions!,
                  ),
                )
              else
                const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }
}

WrapAlignment _wrapAlignment(MainAxisAlignment alignment) {
  switch (alignment) {
    case MainAxisAlignment.start:
      return WrapAlignment.start;
    case MainAxisAlignment.center:
      return WrapAlignment.center;
    case MainAxisAlignment.spaceAround:
      return WrapAlignment.spaceAround;
    case MainAxisAlignment.spaceBetween:
      return WrapAlignment.spaceBetween;
    case MainAxisAlignment.spaceEvenly:
      return WrapAlignment.spaceEvenly;
    case MainAxisAlignment.end:
      return WrapAlignment.end;
  }
}

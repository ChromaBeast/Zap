import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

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

  /// A round badge above the title, and actions of equal width side by side
  /// (the Figma confirm dialogs).
  final Widget? icon;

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
    this.icon,
  })  : assert(title == null || titleText == null),
        assert(content == null || contentText == null);

  @override
  Widget build(BuildContext context) {
    final effectiveTitlePadding =
        titlePadding ?? const EdgeInsets.fromLTRB(24, 24, 24, 0);
    final effectiveContentPadding =
        contentPadding ?? const EdgeInsets.fromLTRB(24, 10, 24, 0);
    final effectiveActionsPadding =
        actionsPadding ?? const EdgeInsets.fromLTRB(24, 24, 24, 24);
    final titleWidget = title ??
        (titleText != null
            ? Text(
                titleText!,
                style: AppTokens.displayMd.copyWith(
                  color: AppTokens.textFor(context),
                ),
              )
            : null);
    final contentWidget = content ??
        (contentText != null
            ? Text(
                contentText!,
                style: AppTokens.body.copyWith(
                  color: AppTokens.mutedTextFor(context),
                  height: 1.5,
                ),
              )
            : null);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Container(
          decoration: BoxDecoration(
            color: AppTokens.elevatedSurfaceFor(context),
            borderRadius: BorderRadius.circular(AppTokens.r28),
            border: Border.all(color: AppTokens.subtleBorderFor(context)),
            boxShadow: AppTokens.shadowMd,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (icon != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Align(
                      alignment: AlignmentDirectional.centerStart, child: icon),
                ),
              if (titleWidget != null)
                Padding(
                  padding: icon != null
                      ? const EdgeInsets.fromLTRB(24, 12, 24, 0)
                      : effectiveTitlePadding,
                  child: titleWidget,
                )
              else
                const SizedBox(height: 14),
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
                  child: icon != null
                      ? Row(children: [
                          for (var i = 0; i < actions!.length; i++) ...[
                            if (i > 0) const SizedBox(width: 12),
                            Expanded(child: actions![i]),
                          ],
                        ])
                      : Wrap(
                          alignment: _wrapAlignment(
                              actionsAlignment ?? MainAxisAlignment.end),
                          spacing: 12,
                          runSpacing: 12,
                          children: actions!,
                        ),
                )
              else
                const SizedBox(height: 24),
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

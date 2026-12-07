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
    final titleText = this.titleText;
    final contentText = this.contentText;
    final titleWidget = title ??
        (titleText != null ? _DialogText(titleText, isTitle: true) : null);
    final contentWidget = content ??
        (contentText != null ? _DialogText(contentText, isTitle: false) : null);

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
              if (actions case final actions? when actions.isNotEmpty)
                Padding(
                  padding: effectiveActionsPadding,
                  child: _DialogActions(
                    actions: actions,
                    equalWidth: icon != null,
                    alignment: actionsAlignment ?? MainAxisAlignment.end,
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

/// Title (display) or body (muted) text for the string constructors.
class _DialogText extends StatelessWidget {
  const _DialogText(this.text, {required this.isTitle});

  final String text;
  final bool isTitle;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: isTitle
          ? AppTokens.displayMd.copyWith(color: AppTokens.textFor(context))
          : AppTokens.body.copyWith(
              color: AppTokens.mutedTextFor(context),
              height: 1.5,
            ),
    );
  }
}

/// Equal-width actions side by side, or a wrapping row aligned by
/// [alignment].
class _DialogActions extends StatelessWidget {
  const _DialogActions({
    required this.actions,
    required this.equalWidth,
    required this.alignment,
  });

  final List<Widget> actions;
  final bool equalWidth;
  final MainAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    if (equalWidth) {
      return Row(children: [
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(child: actions[i]),
        ],
      ]);
    }
    return Wrap(
      alignment: _wrapAlignment(alignment),
      spacing: 12,
      runSpacing: 12,
      children: actions,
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

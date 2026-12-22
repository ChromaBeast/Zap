import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Empty state: icon, title, subtitle and action as a left-aligned block,
/// centred only vertically, so the copy reads from the start edge like the
/// rest of the app.
class AppEmptyState extends StatelessWidget {
  final Widget? icon;
  final IconData? iconData;
  final String? headline;
  final String? subtext;
  final String? title;
  final String? subtitle;
  final Widget? action;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AppEmptyState({
    super.key,
    this.icon,
    this.iconData,
    this.headline,
    this.subtext,
    this.title,
    this.subtitle,
    this.action,
    this.actionLabel,
    this.onAction,
  }) : assert(
          headline != null || title != null,
          'Provide headline or title.',
        );

  @override
  Widget build(BuildContext context) {
    Widget? iconWidget = icon;
    final resolvedTitle = headline ?? title ?? '';
    final resolvedSubtitle = subtext ?? subtitle ?? '';
    if (iconWidget == null && iconData != null) {
      // Empty State: 72px neutral circle, muted icon, no glow.
      iconWidget = Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: AppTokens.elevatedFor(context),
          shape: BoxShape.circle,
        ),
        child: Icon(
          iconData,
          size: 30,
          color: AppTokens.mutedTextFor(context),
        ),
      );
    }

    return LayoutBuilder(builder: (context, constraints) {
      return SingleChildScrollView(
        primary: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.hasBoundedHeight ? constraints.maxHeight : 0,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space32,
              vertical: AppTokens.space48,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (iconWidget != null) ...[
                    iconWidget,
                    const SizedBox(height: AppTokens.space20),
                  ],
                  Text(
                    resolvedTitle,
                    style: AppTokens.titleLg.copyWith(
                      color: AppTokens.textFor(context),
                    ),
                    textAlign: TextAlign.start,
                  ),
                  if (resolvedSubtitle.isNotEmpty) ...[
                    const SizedBox(height: AppTokens.space8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: Text(
                        resolvedSubtitle,
                        style: AppTokens.body.copyWith(
                          color: AppTokens.mutedTextFor(context),
                        ),
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ],
                  if (action != null) ...[
                    const SizedBox(height: AppTokens.space24),
                    action!,
                  ],
                  if (actionLabel != null && onAction != null) ...[
                    const SizedBox(height: AppTokens.space24),
                    _TonalAction(label: actionLabel!, onTap: onAction!),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

/// Compact tonal button: accent tint fill, accent label.
class _TonalAction extends StatelessWidget {
  const _TonalAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTokens.signalBlue
          .withValues(alpha: AppTokens.isDark(context) ? 0.18 : 0.12),
      borderRadius: BorderRadius.circular(AppTokens.r12),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.r12),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space16, vertical: 10),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTokens.titleMd.copyWith(
                fontSize: 14,
                color: AppTokens.accentFor(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

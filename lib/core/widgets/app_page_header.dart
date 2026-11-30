import 'package:zap/core/theme/app_directional_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Large in-page header block with title, optional subtitle, and trailing
/// actions. Distinct from [AppAppBar]: this is body content on scrollable
/// pages (history, friends, scanner status), not a toolbar.
class AppPageHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final Widget? bottom;
  final EdgeInsetsGeometry padding;
  final double bottomSpacing;
  final double bottomHeight;
  final bool implyLeading;
  final VoidCallback? onBack;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;

  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.bottom,
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 8),
    this.bottomSpacing = 14,
    this.bottomHeight = 0,
    this.implyLeading = false,
    this.onBack,
    this.titleStyle,
    this.subtitleStyle,
  });

  @override
  Size get preferredSize => Size.fromHeight(74 + bottomHeight);

  @override
  Widget build(BuildContext context) {
    final resolvedLeading = _buildLeading(context);

    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (resolvedLeading != null) ...[
                  resolvedLeading,
                  const SizedBox(width: AppTokens.space12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: titleStyle ??
                            AppTokens.displayMd.copyWith(
                              color: AppTokens.textFor(context),
                              letterSpacing: AppTokens.trackingTight,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: AppTokens.space4),
                        Text(
                          subtitle!,
                          style: subtitleStyle ??
                              AppTokens.bodyMd.copyWith(
                                color: AppTokens.mutedTextFor(context),
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (actions.isNotEmpty) ...[
                  const SizedBox(width: AppTokens.space12),
                  ..._buildActions(),
                ],
              ],
            ),
            if (bottom != null) ...[
              SizedBox(height: bottomSpacing),
              bottom!,
            ],
          ],
        ),
      ),
    );
  }

  Widget? _buildLeading(BuildContext context) {
    if (leading != null) {
      return leading;
    }

    if (!implyLeading || !Navigator.of(context).canPop()) {
      return null;
    }

    return AppPageHeaderButton(
      icon: AppDirectionalIcons.arrowLeft,
      onPressed: onBack ?? () => Navigator.of(context).maybePop(),
    );
  }

  List<Widget> _buildActions() {
    final children = <Widget>[];
    for (var index = 0; index < actions.length; index++) {
      if (index > 0) {
        children.add(const SizedBox(width: AppTokens.space8));
      }
      children.add(actions[index]);
    }
    return children;
  }
}

class AppPageHeaderButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final Color? borderColor;
  final double size;
  final double iconSize;

  const AppPageHeaderButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.foregroundColor,
    this.backgroundColor,
    this.borderColor,
    this.size = 44,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppTokens.r14),
        child: Ink(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: backgroundColor ?? AppTokens.elevatedSurfaceFor(context),
            borderRadius: BorderRadius.circular(AppTokens.r14),
            border: Border.all(
              color: borderColor ?? AppTokens.subtleBorderFor(context),
            ),
          ),
          child: Icon(
            icon,
            size: iconSize,
            color: foregroundColor ?? AppTokens.textFor(context),
          ),
        ),
      ),
    );
  }
}

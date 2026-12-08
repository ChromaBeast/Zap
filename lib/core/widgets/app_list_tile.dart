import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_pressable.dart';

class AppListTile extends StatefulWidget {
  final Widget? leading;
  final String? title;
  final Widget? titleWidget;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;
  final Color? titleColor;

  const AppListTile({
    super.key,
    this.leading,
    this.title,
    this.titleWidget,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showDivider = false,
    this.titleColor,
  }) : assert(
          title != null || titleWidget != null,
          'Either title or titleWidget must be provided',
        );

  @override
  State<AppListTile> createState() => _ZapListTileState();
}

class _ZapListTileState extends State<AppListTile> {
  @override
  Widget build(BuildContext context) {
    final tileContent = Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppTokens.space12,
        horizontal: AppTokens.space16,
      ),
      child: _ListTileRow(
        leading: widget.leading,
        titleWidget: widget.titleWidget,
        title: widget.title,
        titleColor: widget.titleColor,
        subtitle: widget.subtitle,
        trailing: widget.trailing,
      ),
    );

    Widget content = tileContent;

    if (widget.onTap != null) {
      content = Semantics(
        button: true,
        label: widget.title,
        child: AppPressable(
          onTap: widget.onTap,
          builder: (context,
              {required hovered, required pressed, required focused}) {
            return AnimatedContainer(
              duration: AppMotion.quick,
              curve: AppMotion.ease,
              color: pressed || hovered || focused
                  ? AppTokens.elevatedFor(context).withValues(alpha: 0.6)
                  : Colors.transparent,
              child: tileContent,
            );
          },
        ),
      );
    }

    if (!widget.showDivider) return content;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        content,
        Padding(
          padding: EdgeInsetsDirectional.only(
            // Align with the title: 16 padding + 40 leading tile + 12 gap.
            start: widget.leading != null ? 68 : AppTokens.space16,
          ),
          child: Container(
            height: 1,
            color: AppTokens.subtleBorderFor(context),
          ),
        ),
      ],
    );
  }
}

class _ListTileRow extends StatelessWidget {
  const _ListTileRow({
    required this.leading,
    required this.titleWidget,
    required this.title,
    required this.titleColor,
    required this.subtitle,
    required this.trailing,
  });

  final Widget? leading;
  final Widget? titleWidget;
  final String? title;
  final Color? titleColor;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (leading != null) ...[
          leading!,
          const SizedBox(width: AppTokens.space12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              titleWidget ??
                  Text(
                    title ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTokens.titleMd.copyWith(
                      color: titleColor ?? AppTokens.textFor(context),
                    ),
                  ),
              if (subtitle != null) ...[
                const SizedBox(height: AppTokens.space2),
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTokens.bodyMd.copyWith(
                    color: AppTokens.mutedTextFor(context),
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AppTokens.space12),
          trailing!,
        ],
      ],
    );
  }
}

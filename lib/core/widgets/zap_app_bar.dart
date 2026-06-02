import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_text_styles.dart';

class ZapAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? title;
  final String? titleText;
  final Widget? leading;
  final List<Widget>? actions;
  final bool showDivider;

  const ZapAppBar({
    super.key,
    this.title,
    this.titleText,
    this.leading,
    this.actions,
    this.showDivider = false,
  });

  @override
  Widget build(BuildContext context) {
    final ModalRoute<dynamic>? parentRoute = ModalRoute.of(context);
    final bool canPop = parentRoute?.canPop ?? false;

    Widget? leadingWidget = leading;
    if (leadingWidget == null && canPop) {
      leadingWidget = IconButton(
        icon: const Icon(LucideIcons.chevronLeft, size: 24),
        onPressed: () => Navigator.maybePop(context),
      );
    }

    return AppBar(
      title: title ?? (titleText != null
          ? Text(
              titleText!,
              style: AppTextStyles.titleLarge.copyWith(
                color: AppColors.getTextPrimary(context),
              ),
            )
          : null),
      leading: leadingWidget,
      actions: actions,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      bottom: showDivider
          ? PreferredSize(
              preferredSize: const Size.fromHeight(1.0),
              child: Container(
                color: AppColors.getBorder(context),
                height: 1.0,
              ),
            )
          : null,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight + (showDivider ? 1.0 : 0.0));
}

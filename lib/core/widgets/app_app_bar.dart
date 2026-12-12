import 'package:zap/core/theme/app_directional_icons.dart';
import 'package:zap/l10n/app_copy.dart';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? title;
  final String? titleText;
  final Widget? leading;
  final List<Widget>? actions;
  final bool showDivider;
  final bool transparent;
  final bool centerTitle;
  final bool blur;

  const AppAppBar({
    super.key,
    this.title,
    this.titleText,
    this.leading,
    this.actions,
    this.showDivider = false,
    this.transparent = true,
    this.centerTitle = false,
    this.blur = true,
  });

  @override
  Widget build(BuildContext context) {
    final parentRoute = ModalRoute.of(context);
    final canPop = parentRoute?.canPop ?? false;

    // A custom leading (a 48px circle) would otherwise sit flush with the
    // screen edge; give it the same 8px inset as the default back button.
    Widget? leadingWidget = leading == null
        ? null
        : Padding(
            padding: const EdgeInsetsDirectional.only(start: AppTokens.space8),
            child: leading,
          );
    if (leadingWidget == null && canPop) {
      leadingWidget = IconButton(
        tooltip: AppCopy.text('uic2954bc2'),
        icon: const Icon(AppDirectionalIcons.chevronLeft, size: 24),
        onPressed: () => Navigator.maybePop(context),
      );
    }

    final appBar = AppBar(
      title: title ??
          (titleText != null
              ? Text(
                  titleText!,
                  style: AppTokens.titleLg.copyWith(
                    color: AppTokens.textFor(context),
                  ),
                )
              : null),
      leading: leadingWidget,
      leadingWidth: leading != null ? 64 : null,
      actions: actions,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: centerTitle,
      foregroundColor: AppTokens.textFor(context),
      backgroundColor: transparent
          ? AppTokens.backgroundFor(context).withValues(alpha: 0.01)
          : AppTokens.backgroundFor(context).withValues(alpha: 0.92),
      bottom: showDivider
          ? PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(
                height: 1,
                color: AppTokens.subtleBorderFor(context),
              ),
            )
          : null,
    );

    if (!blur) return appBar;

    return PreferredSize(
      preferredSize: preferredSize,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: appBar,
        ),
      ),
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (showDivider ? 1.0 : 0.0));
}

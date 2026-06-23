import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ZapAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? title;
  final String? titleText;
  final Widget? leading;
  final List<Widget>? actions;
  final bool showDivider;
  final bool transparent;
  final bool centerTitle;
  final bool blur;

  const ZapAppBar({
    super.key,
    this.title,
    this.titleText,
    this.leading,
    this.actions,
    this.showDivider = false,
    this.transparent = true,
    this.centerTitle = false,
    this.blur = false,
  });

  @override
  Widget build(BuildContext context) {
    final parentRoute = ModalRoute.of(context);
    final canPop = parentRoute?.canPop ?? false;

    Widget? leadingWidget = leading;
    if (leadingWidget == null && canPop) {
      leadingWidget = IconButton(
        tooltip: 'Back',
        icon: const Icon(LucideIcons.chevron_left, size: 24),
        onPressed: () => Navigator.maybePop(context),
      );
    }

    final appBar = AppBar(
      title: title ??
          (titleText != null
              ? Text(
                  titleText!,
                  style: ZapTokens.titleLg.copyWith(
                    color: ZapTokens.textFor(context),
                  ),
                )
              : null),
      leading: leadingWidget,
      actions: actions,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: centerTitle,
      foregroundColor: ZapTokens.textFor(context),
      backgroundColor: transparent
          ? Colors.transparent
          : ZapTokens.cardFor(context).withValues(alpha: 0.92),
      bottom: showDivider
          ? PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(
                height: 1,
                color: ZapTokens.elevatedFor(context).withValues(alpha: 0.7),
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

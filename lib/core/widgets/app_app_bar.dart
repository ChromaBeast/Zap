import 'package:zap/core/theme/app_directional_icons.dart';
import 'package:zap/l10n/app_copy.dart';
import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/theme/desktop_platform.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? title;
  final String? titleText;
  final Widget? leading;
  final List<Widget>? actions;
  final bool showDivider;
  final bool transparent;
  final bool centerTitle;

  /// Off by default: the body never scrolls under the bar, so the backdrop
  /// blur only smeared the route-transition edge shadow under the left side.
  final bool blur;

  /// Desktop only: widest the bar's content may be (match the body's
  /// `ResponsiveContent.maxWidth`); defaults to the shared content width.
  final double? contentMaxWidth;

  const AppAppBar({
    super.key,
    this.title,
    this.titleText,
    this.leading,
    this.actions,
    this.showDivider = false,
    this.transparent = true,
    this.centerTitle = false,
    this.blur = false,
    this.contentMaxWidth,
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

    final desktop = isDesktopTarget && leading == null;
    final appBar = AppBar(
      title: desktop
          ? _desktopTitle(context, leadingWidget)
          : title ??
              (titleText != null
                  ? Text(
                      titleText!,
                      style: AppTokens.titleLg.copyWith(
                        color: AppTokens.textFor(context),
                      ),
                    )
                  : null),
      leading: desktop ? null : leadingWidget,
      automaticallyImplyLeading: !desktop,
      titleSpacing: desktop ? 0 : null,
      leadingWidth: leading != null ? 64 : null,
      actions: desktop ? null : actions,
      elevation: 0,
      scrolledUnderElevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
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

  /// Desktop: back button, page-size title and actions share the body's
  /// content width and padding instead of hugging the window edges.
  Widget _desktopTitle(BuildContext context, Widget? back) {
    final headline = title != null
        ? FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: title,
          )
        : Text(
            titleText ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTokens.displayMd.copyWith(
              color: AppTokens.textFor(context),
              letterSpacing: AppTokens.trackingTight,
            ),
          );
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final boxWidth = math.min(
        width,
        contentMaxWidth ?? appContentMaxWidthFor(width),
      );
      final inset = appHorizontalPaddingFor(boxWidth);
      return Align(
        alignment: Alignment.center,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: boxWidth,
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: math.max(0, inset - 12),
              end: math.max(0, inset - 8),
            ),
            child: Row(children: [
              if (back != null) ...[
                back,
                const SizedBox(width: AppTokens.space8),
              ],
              Expanded(child: headline),
              if (actions != null) ...actions!,
            ]),
          ),
        ),
      );
    });
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (showDivider ? 1.0 : 0.0));
}

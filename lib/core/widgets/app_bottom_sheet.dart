import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/theme/desktop_platform.dart';
import 'package:zap/core/widgets/app_dialog_surface.dart';
import 'package:zap/core/widgets/app_sheet_header.dart';
import 'package:zap/shared/widgets/surfaces/bottom_sheet_drag_handle.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

/// Width of the centred dialog a sheet becomes on desktop/wide layouts.
const double _dialogMaxWidth = 520;

class AppBottomSheet extends StatelessWidget {
  final String? title;
  final Widget child;
  final List<Widget>? actions;
  final bool handle;

  const AppBottomSheet({
    super.key,
    this.title,
    required this.child,
    this.actions,
    this.handle = true,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    String? title,
    required Widget child,
    List<Widget>? actions,
    bool isScrollControlled = false,
    bool handle = true,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktopPlatform =
        Theme.of(context).platform == TargetPlatform.windows ||
            Theme.of(context).platform == TargetPlatform.linux ||
            Theme.of(context).platform == TargetPlatform.macOS;
    final useDialog = isDesktopPlatform || appUsesTwoPaneLayout(width);

    if (useDialog) {
      return showDialog<T>(
        context: context,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          // Desktop: sheets become centred ~520px dialogs.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _dialogMaxWidth),
            child: AppDialogSurface(
              title: title,
              actions: actions,
              child: child,
            ),
          ),
        ),
      );
    }

    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      // A tall sheet with the keyboard up must stop below the status bar.
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: AppMotion.fadeFor(context, AppMotion.normal),
        curve: AppMotion.sheet,
        builder: (context, value, child) => Transform.translate(
          offset: AppMotion.offsetFor(
            context,
            Offset(0, 24 * (1 - value)),
          ),
          child: Opacity(
            opacity: AppMotion.isReduced(context) ? 1 : value.clamp(0, 1),
            child: child,
          ),
        ),
        child: AppBottomSheet(
          title: title,
          actions: actions,
          handle: handle,
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isDesktopTarget) return _buildDesktop(context);
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: appSheetMaxWidth(context)),
        child: _buildSurface(context),
      ),
    );
  }

  /// Inside a desktop dialog frame: no handle, no own surface or top-only
  /// rounding.
  Widget _buildDesktop(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppTokens.space24,
        AppTokens.space24,
        AppTokens.space24,
        MediaQuery.viewInsetsOf(context).bottom + AppTokens.space24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            AppSheetHeader(title: title!),
            const SizedBox(height: AppTokens.space16),
          ],
          Flexible(child: SingleChildScrollView(child: child)),
          if (actions != null && actions!.isNotEmpty) ...[
            const SizedBox(height: AppTokens.space24),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppTokens.space12,
              runSpacing: AppTokens.space8,
              children: actions!,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSurface(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTokens.elevatedSurfaceFor(context),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppTokens.r28),
        ),
        boxShadow: AppTokens.shadowMd,
      ),
      padding: EdgeInsets.only(
        top: handle ? 0 : AppTokens.space20,
        left: AppTokens.space24,
        right: AppTokens.space24,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppTokens.space24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (handle) const BottomSheetDragHandle(),
          if (title != null) ...[
            AppSheetHeader(title: title!),
            const SizedBox(height: AppTokens.space16),
          ],
          Flexible(child: SingleChildScrollView(child: child)),
          if (actions != null && actions!.isNotEmpty) ...[
            const SizedBox(height: AppTokens.space24),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppTokens.space12,
              runSpacing: AppTokens.space8,
              children: actions!,
            ),
          ],
        ],
      ),
    );
  }
}

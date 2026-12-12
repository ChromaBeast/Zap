import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/theme/desktop_platform.dart';

/// Width of the centred dialog a sheet becomes on desktop.
const double kDesktopSheetDialogWidth = 520;

/// Presents [builder]'s content as a modal bottom sheet on phones/tablets and
/// as a centred, rounded dialog on macOS/Windows/Linux (Esc and a click outside
/// dismiss it, focus stays inside). Return values match
/// [showModalBottomSheet].
///
/// [mobileWrapper] only applies to the bottom-sheet path.
Future<T?> showAdaptiveSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool useSafeArea = false,
  Color? backgroundColor,
  Color? barrierColor,
  Widget Function(BuildContext context, Widget child)? mobileWrapper,
}) {
  if (isDesktopTarget) {
    return showDialog<T>(
      context: context,
      barrierColor: barrierColor,
      builder: (ctx) => DesktopSheetDialog(child: builder(ctx)),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    backgroundColor: backgroundColor,
    barrierColor: barrierColor,
    builder: (ctx) {
      final child = builder(ctx);
      return mobileWrapper == null ? child : mobileWrapper(ctx, child);
    },
  );
}

/// Rounded, width-limited dialog frame for content designed as a sheet.
class DesktopSheetDialog extends StatelessWidget {
  const DesktopSheetDialog({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTokens.elevatedSurfaceFor(context),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.all(AppTokens.space24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.r28),
        side: BorderSide(color: AppTokens.subtleBorderFor(context)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: kDesktopSheetDialogWidth),
        child: child,
      ),
    );
  }
}

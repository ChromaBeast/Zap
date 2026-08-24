part of 'zap.dart';

int _activeOverlaysCount = 0;

Future<T?> _showZapDialog<T>(
  Widget widget, {
  bool barrierDismissible = true,
}) {
  final ctx = Zap.context;
  if (ctx == null) return Future<T?>.value();
  _activeOverlaysCount++;
  return showDialog<T>(
    context: ctx,
    barrierDismissible: barrierDismissible,
    builder: (_) => widget,
  ).then((value) {
    _activeOverlaysCount--;
    return value;
  });
}

Future<T?> _showZapBottomSheet<T>(
  Widget widget, {
  bool isScrollControlled = true,
  bool ignoreSafeArea = false,
  Color? backgroundColor,
}) {
  final ctx = Zap.context;
  if (ctx == null) return Future<T?>.value();
  _activeOverlaysCount++;
  return showModalBottomSheet<T>(
    context: ctx,
    isScrollControlled: isScrollControlled,
    useSafeArea: !ignoreSafeArea,
    backgroundColor: backgroundColor,
    builder: (_) => Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: appSheetMaxWidth(ctx)),
        child: widget,
      ),
    ),
  ).then((value) {
    _activeOverlaysCount--;
    return value;
  });
}

void _zapBack<T>({T? result, bool closeOverlays = false}) {
  final nav = appRootNavigatorKey.currentState;
  if (nav != null && nav.canPop()) {
    nav.pop<T>(result);
  }
}

Future<T?> _zapTo<T>(
  Object page, {
  Transition? transition,
}) {
  final Widget child = page is Widget Function() ? page() : page as Widget;
  return appRootNavigatorKey.currentState!.push<T>(
    MaterialPageRoute<T>(builder: (_) => child),
  );
}

Future<T?> _zapToNamed<T>(String location, {Object? arguments}) async {
  Zap._arguments = arguments;
  Zap.context!.push(location);
  return null;
}

Future<void> _zapOffAllNamed(String location, {Object? arguments}) async {
  Zap._arguments = arguments;
  Zap.context!.go(location);
}

Future<void> _zapOffNamed(String location, {Object? arguments}) async {
  Zap._arguments = arguments;
  Zap.context!.go(location);
}

Future<T?>? _zapSnackbar<T>(
  String title,
  String message, {
  SnackPosition snackPosition = SnackPosition.top,
}) {
  return _zapRawSnackbar<T>(
    messageText: Text('$title\n$message'),
    snackPosition: snackPosition,
  );
}

Future<T?> _zapDefaultDialog<T>({
  String? title,
  String? middleText,
  Widget? content,
  Widget? confirm,
  Widget? cancel,
  String? textConfirm,
  String? textCancel,
  Color? confirmTextColor,
  Color? buttonColor,
  VoidCallback? onConfirm,
}) {
  return _showZapDialog<T>(
    AlertDialog(
      title: title == null ? null : Text(title),
      content: content ?? (middleText == null ? null : Text(middleText)),
      actions: [
        if (cancel != null)
          cancel
        else if (textCancel != null)
          TextButton(onPressed: Zap.back, child: Text(textCancel)),
        if (confirm != null)
          confirm
        else if (textConfirm != null)
          FilledButton(
            style: buttonColor == null
                ? null
                : FilledButton.styleFrom(backgroundColor: buttonColor),
            onPressed: onConfirm,
            child: Text(
              textConfirm,
              style: confirmTextColor == null
                  ? null
                  : TextStyle(color: confirmTextColor),
            ),
          ),
      ],
    ),
  );
}

Future<T?>? _zapRawSnackbar<T>({
  SnackStyle snackStyle = SnackStyle.floating,
  SnackPosition snackPosition = SnackPosition.bottom,
  EdgeInsets margin = EdgeInsets.zero,
  double borderRadius = 0,
  EdgeInsets padding = const EdgeInsets.all(16),
  Color? backgroundColor,
  Color? borderColor,
  double borderWidth = 0,
  Duration duration = const Duration(seconds: 3),
  Duration animationDuration = const Duration(milliseconds: 250),
  List<BoxShadow>? boxShadows,
  bool shouldIconPulse = false,
  bool isDismissible = true,
  Curve forwardAnimationCurve = Curves.easeOut,
  Curve reverseAnimationCurve = Curves.easeIn,
  Widget? messageText,
}) {
  final ctx = Zap.context;
  if (ctx == null) return null;
  ScaffoldMessenger.of(ctx).showSnackBar(
    SnackBar(
      content: messageText ?? const SizedBox.shrink(),
      duration: duration,
      behavior: SnackBarBehavior.floating,
      margin: margin,
      padding: padding,
      backgroundColor: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: borderColor == null
            ? BorderSide.none
            : BorderSide(color: borderColor, width: borderWidth),
      ),
    ),
  );
  return null;
}

void _zapCloseCurrentSnackbar() {
  final ctx = Zap.context;
  if (ctx != null) ScaffoldMessenger.of(ctx).hideCurrentSnackBar();
}

void _zapCloseAllSnackbars() {
  final ctx = Zap.context;
  if (ctx != null) ScaffoldMessenger.of(ctx).clearSnackBars();
}

bool? _zapIsDialogOpen() {
  return _activeOverlaysCount > 0;
}

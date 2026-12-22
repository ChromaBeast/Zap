import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Status bar styles. Zap draws edge to edge, so the bar itself stays
/// transparent and only its icons change to read on the screen behind them.
/// The navigation bar is left to the platform's edge-to-edge setup.
class AppSystemBars {
  const AppSystemBars._();

  /// Light icons, for dark screens such as the file preview.
  static const SystemUiOverlayStyle lightIcons = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  );

  /// Dark icons, for light screens.
  static const SystemUiOverlayStyle darkIcons = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  );

  /// Icons that read on a [background] of this brightness.
  static SystemUiOverlayStyle forBackground(Brightness background) =>
      background == Brightness.dark ? lightIcons : darkIcons;
}

/// Sets the status bar for the whole app from the theme's brightness, so a
/// screen without an app bar never keeps the icons a previous screen set.
class AppSystemBarsRegion extends StatelessWidget {
  const AppSystemBarsRegion({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemBars.forBackground(Theme.of(context).brightness),
      child: child,
    );
  }
}

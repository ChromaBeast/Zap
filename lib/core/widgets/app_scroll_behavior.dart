import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// App-wide scroll behavior: mouse-wheel and trackpad drag work on desktop,
/// touch keeps its native physics, and lists never bounce on Windows/Android
/// where a rubber-band reads as foreign.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}

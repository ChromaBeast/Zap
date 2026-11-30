import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Resizes a live page, including short desktop windows and larger system text.
Future<void> checkResponsiveScreen(
  WidgetTester tester, {
  required Widget page,
  required Widget Function(Widget) wrap,
  List<Size> sizes = const [
    Size(700, 520),
    Size(900, 600),
    Size(1280, 720),
    Size(1920, 1080),
  ],
}) async {
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final originalPlatform = debugDefaultTargetPlatformOverride;
  final originalErrorHandler = FlutterError.onError;
  FlutterErrorDetails? lastError;
  FlutterError.onError = (details) {
    lastError = details;
    originalErrorHandler?.call(details);
  };
  addTearDown(() => debugDefaultTargetPlatformOverride = originalPlatform);
  try {
    for (final platform in [TargetPlatform.macOS, TargetPlatform.windows]) {
      debugDefaultTargetPlatformOverride = platform;
      for (final size in sizes) {
        for (final scale in [1.0, 1.5]) {
          tester.view.physicalSize = size;
          await tester.pumpWidget(wrap(Builder(builder: (context) {
            return Theme(
              data: Theme.of(context).copyWith(platform: platform),
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(scale),
                  disableAnimations: true,
                ),
                child: page,
              ),
            );
          })));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.takeException(), isNull,
              reason:
                  '${page.runtimeType}: $platform $size text=$scale\n${lastError ?? ""}');
        }
      }
    }
  } finally {
    debugDefaultTargetPlatformOverride = originalPlatform;
    FlutterError.onError = originalErrorHandler;
  }
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

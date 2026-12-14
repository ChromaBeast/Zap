import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/core/theme/app_color_schemes.dart';
import 'package:zap/shared/widgets/feedback/launch_splash.dart';

String _hex(Color color) => color
    .toARGB32()
    .toRadixString(16)
    .padLeft(8, '0')
    .substring(2)
    .toUpperCase();

/// Decodes a PNG from the repository; call inside `tester.runAsync`.
Future<ui.Image> _png(String path) async {
  final codec =
      await ui.instantiateImageCodec(File(path).readAsBytesSync());
  return (await codec.getNextFrame()).image;
}

Future<Color> _firstPixel(String path) async {
  final image = await _png(path);
  final bytes = (await image.toByteData())!;
  return Color.fromARGB(
    bytes.getUint8(3),
    bytes.getUint8(0),
    bytes.getUint8(1),
    bytes.getUint8(2),
  );
}

void main() {
  void platformBrightness(WidgetTester tester, Brightness brightness) {
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  }

  Color splashBackground(WidgetTester tester) => tester
      .widget<ColoredBox>(find
          .descendant(
            of: find.byType(LaunchSplash),
            matching: find.byType(ColoredBox),
          )
          .first)
      .color;

  Widget host(Widget child, {ThemeData? theme}) => MaterialApp(
        theme: theme ?? AppTheme.lightTheme,
        home: child,
      );

  group('native launch screens', () {
    test('use the app surface colours', () {
      expect(LaunchSplash.lightBackground, AppColorSchemes.light.surface);
      expect(LaunchSplash.darkBackground, AppColorSchemes.dark.surface);
    });

    test('Android and web resources carry the same colours', () {
      final light = _hex(LaunchSplash.lightBackground);
      final dark = _hex(LaunchSplash.darkBackground);
      const res = 'android/app/src/main/res';
      expect(File('$res/values/colors.xml').readAsStringSync(),
          contains('<color name="splash_background">#FF$light</color>'));
      expect(File('$res/values-night/colors.xml').readAsStringSync(),
          contains('<color name="splash_background">#FF$dark</color>'));
      final web = File('web/index.html').readAsStringSync().toUpperCase();
      expect(web, contains('BACKGROUND: #$light;'));
      expect(web, contains('HTML, BODY, #ZAP-SPLASH { BACKGROUND: #$dark; }'));
    });

    testWidgets('iOS launch background images carry the same colours',
        (tester) async {
      const set = 'ios/Runner/Assets.xcassets/LaunchBackground.imageset';
      final colours = await tester.runAsync(() async => [
            await _firstPixel('$set/background.png'),
            await _firstPixel('$set/background_dark.png'),
          ]);
      expect(colours, [LaunchSplash.lightBackground, LaunchSplash.darkBackground]);
    });

    testWidgets('every platform draws the mark at the same size',
        (tester) async {
      final size = LaunchSplash.markSize.toInt();
      final widths = await tester.runAsync(() async => [
            for (final path in [
              'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage.png',
              'android/app/src/main/res/drawable-mdpi/splash_mark.png',
            ])
              (await _png(path)).width,
            (await _png('web/splash/zap_splash_mark.png')).width ~/ 2,
          ]);
      expect(widths, [size, size, size]);
      expect(
        File('ios/Runner/Base.lproj/LaunchScreen.storyboard').readAsStringSync(),
        contains('<image name="LaunchImage" width="$size" height="$size"/>'),
      );
      expect(File('web/index.html').readAsStringSync(),
          contains('width: ${size}px; height: ${size}px;'));
    });
  });

  testWidgets('first frame matches the native screen, then eases to the theme',
      (tester) async {
    platformBrightness(tester, Brightness.light);
    await tester.pumpWidget(host(
      const LaunchSplash(message: 'Starting Zap…'),
      theme: AppTheme.darkTheme,
    ));
    expect(splashBackground(tester), LaunchSplash.lightBackground);

    await tester.pumpAndSettle();
    expect(splashBackground(tester),
        AppTheme.darkTheme.scaffoldBackgroundColor);
  });

  testWidgets('dark devices start on the dark surface', (tester) async {
    platformBrightness(tester, Brightness.dark);
    await tester.pumpWidget(host(const LaunchSplash(message: 'Starting Zap…')));
    expect(splashBackground(tester), LaunchSplash.darkBackground);
    await tester.pumpAndSettle();
  });

  testWidgets('the message is announced at once and shown only on a slow start',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(host(const LaunchSplash(message: 'Starting Zap…')));

    double opacity() => tester
        .widget<AnimatedOpacity>(find.byType(AnimatedOpacity))
        .opacity;
    expect(opacity(), 0);
    expect(find.bySemanticsLabel('Starting Zap…'), findsOneWidget);

    await tester.pump(LaunchSplash.messageDelay);
    expect(opacity(), 1);
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  group('hand-off', () {
    Widget handoff({required bool splash}) => host(LaunchSplashHandoff(
          showsSplash: splash,
          child: splash
              ? const LaunchSplash(message: 'Starting Zap…')
              : const Text('Home'),
        ));

    testWidgets('the next screen appears under the fading splash',
        (tester) async {
      await tester.pumpWidget(handoff(splash: true));
      await tester.pump();
      await tester.pumpWidget(handoff(splash: false));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Home'), findsOneWidget);
      expect(find.byType(LaunchSplash), findsOneWidget);
      // The splash is painted last, so it covers the incoming screen.
      final stack = tester.widget<Stack>(find
          .ancestor(of: find.text('Home'), matching: find.byType(Stack))
          .first);
      expect(
        find.descendant(
          of: find.byWidget(stack.children.last),
          matching: find.byType(LaunchSplash),
        ),
        findsOneWidget,
      );

      await tester.pumpAndSettle();
      expect(find.byType(LaunchSplash), findsNothing);
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('a splash that comes back is painted over the last screen',
        (tester) async {
      await tester.pumpWidget(handoff(splash: false));
      await tester.pumpWidget(handoff(splash: true));
      await tester.pump(const Duration(milliseconds: 50));

      final stack = tester.widget<Stack>(find
          .ancestor(of: find.text('Home'), matching: find.byType(Stack))
          .first);
      expect(
        find.descendant(
          of: find.byWidget(stack.children.last),
          matching: find.byType(LaunchSplash),
        ),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsNothing);
    });

    testWidgets('swaps between other screens are not animated',
        (tester) async {
      Widget screen(String text) => host(LaunchSplashHandoff(
            showsSplash: false,
            child: Text(text),
          ));
      await tester.pumpWidget(screen('Login'));
      await tester.pumpWidget(screen('Onboarding'));
      expect(find.text('Login'), findsNothing);
      expect(find.text('Onboarding'), findsOneWidget);
    });
  });
}

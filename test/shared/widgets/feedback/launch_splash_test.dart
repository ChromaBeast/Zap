import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/core/theme/app_color_schemes.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/shared/widgets/feedback/launch_splash.dart';
import 'package:zap/shared/widgets/feedback/launch_splash_handoff.dart';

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

/// The box around every pixel that isn't fully transparent.
Future<Rect> _opaqueBounds(ui.Image image) async {
  final bytes = (await image.toByteData())!;
  var left = image.width, top = image.height, right = -1, bottom = -1;
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      if (bytes.getUint8((y * image.width + x) * 4 + 3) == 0) continue;
      if (x < left) left = x;
      if (x > right) right = x;
      if (y < top) top = y;
      if (y > bottom) bottom = y;
    }
  }
  return Rect.fromLTRB(left.toDouble(), top.toDouble(), right + 1.0,
      bottom + 1.0);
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
    test('use the brand colours', () {
      expect(LaunchSplash.lightBackground, AppGoldenPalette.main);
      expect(LaunchSplash.darkBackground, AppGoldenPalette.dark);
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

    testWidgets('every platform draws the lockup at the same size',
        (tester) async {
      final size = LaunchSplash.lockupSize.toInt();
      const res = 'android/app/src/main/res';
      final widths = await tester.runAsync(() async => [
            for (final path in [
              'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage.png',
              '$res/drawable-mdpi/splash_lockup.png',
            ])
              (await _png(path)).width,
            (await _png('web/splash/zap_splash_lockup.png')).width ~/ 2,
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

  testWidgets('Android 12+ icon is the lockup, centred in its 288 dp canvas',
      (tester) async {
    const res = 'android/app/src/main/res';
    final boxes = await tester.runAsync(() async => [
          for (final scale in const {'mdpi': 1, 'xxxhdpi': 4}.entries)
            [
              scale.value,
              await _png('$res/drawable-${scale.key}/splash_lockup.png'),
              await _png('$res/drawable-${scale.key}/splash_lockup_android12.png'),
            ],
        ]);
    for (final entry in boxes!) {
      final scale = entry[0] as int;
      final lockup = entry[1] as ui.Image;
      final icon = entry[2] as ui.Image;
      expect(icon.width, 288 * scale);
      expect(icon.height, 288 * scale);
      final offset = (icon.width - lockup.width) ~/ 2;
      final lockupBox = (await tester.runAsync(() => _opaqueBounds(lockup)))!;
      final iconBox = (await tester.runAsync(() => _opaqueBounds(icon)))!;
      expect(iconBox, lockupBox.shift(Offset(offset.toDouble(), offset.toDouble())));
      // Inside the 192 dp circle Android 12 masks the icon to.
      final centre = Offset(icon.width / 2, icon.height / 2);
      final radius = 96.0 * scale;
      for (final corner in [iconBox.topLeft, iconBox.topRight,
          iconBox.bottomLeft, iconBox.bottomRight]) {
        expect((corner - centre).distance, lessThan(radius + scale));
      }
    }
  });

  testWidgets('keeps the native screen\'s colour whatever the app theme',
      (tester) async {
    platformBrightness(tester, Brightness.light);
    await tester.pumpWidget(host(
      const LaunchSplash(message: 'Starting Zap…'),
      theme: AppTheme.darkTheme,
    ));
    expect(splashBackground(tester), LaunchSplash.lightBackground);

    await tester.pumpAndSettle();
    expect(splashBackground(tester), LaunchSplash.lightBackground);
  });

  testWidgets('dark devices get the navy splash', (tester) async {
    platformBrightness(tester, Brightness.dark);
    await tester.pumpWidget(host(const LaunchSplash(message: 'Starting Zap…')));
    expect(splashBackground(tester), LaunchSplash.darkBackground);
    await tester.pumpAndSettle();
  });

  testWidgets('status bar icons are white on the brand colour',
      (tester) async {
    await tester.pumpWidget(host(const LaunchSplash(message: 'Starting Zap…')));
    final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(find
        .descendant(
          of: find.byType(LaunchSplash),
          matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
        )
        .first);
    expect(region.value.statusBarIconBrightness, Brightness.light);
    await tester.pumpAndSettle();
  });

  test('the message reads on both brand colours', () {
    expect(LaunchSplash.messageColor(Brightness.light), AppGoldenPalette.ink);
    expect(LaunchSplash.messageColor(Brightness.dark), const Color(0xCCFFFFFF));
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

  group('loading pulse', () {
    double lockupScale(WidgetTester tester) => tester
        .widget<Transform>(find
            .ancestor(of: find.byType(Image), matching: find.byType(Transform))
            .first)
        .transform
        .getMaxScaleOnAxis();

    test('beat and rings start from rest', () {
      expect(LaunchSplash.beatScale(Duration.zero), 1);
      expect(LaunchSplash.ringOpacity(0), 0);
      expect(LaunchSplash.ringOpacity(1), 0);
      expect(LaunchSplash.ringOpacity(0.2), greaterThan(0));
      expect(
          LaunchSplash.beatScale(const Duration(milliseconds: 150)), greaterThan(1));
      expect(LaunchSplash.beatScale(const Duration(milliseconds: 400)), 1);
    });

    testWidgets('the lockup beats while Zap starts, then rests',
        (tester) async {
      await tester.pumpWidget(host(const LaunchSplash(message: 'Starting Zap…')));
      expect(lockupScale(tester), 1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(lockupScale(tester), greaterThan(1));

      await tester.pump(LaunchSplash.pulseFor);
      await tester.pump();
      expect(lockupScale(tester), 1);
    });

    testWidgets('reduced motion keeps the splash still', (tester) async {
      await tester.pumpWidget(host(Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: const LaunchSplash(message: 'Starting Zap…'),
        ),
      )));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(lockupScale(tester), 1);
      await tester.pump(LaunchSplash.messageDelay);
    });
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

    double scaleOf(WidgetTester tester, Finder child) => tester
        .widget<Transform>(find
            .ancestor(of: child, matching: find.byType(Transform))
            .first)
        .transform
        .getMaxScaleOnAxis();

    testWidgets('the splash grows as it leaves and the screen settles in',
        (tester) async {
      await tester.pumpWidget(handoff(splash: true));
      await tester.pump();
      await tester.pumpWidget(handoff(splash: false));
      await tester.pump(const Duration(milliseconds: 100));

      final splashScale = scaleOf(tester, find.byType(LaunchSplash));
      final contentScale = scaleOf(tester, find.text('Home'));
      expect(splashScale, greaterThan(1));
      expect(splashScale, lessThanOrEqualTo(LaunchSplashHandoff.splashEndScale));
      expect(contentScale, lessThan(1));
      expect(contentScale,
          greaterThanOrEqualTo(LaunchSplashHandoff.contentStartScale));

      await tester.pumpAndSettle();
      expect(scaleOf(tester, find.text('Home')), 1);
    });

    testWidgets('a splash that comes back only fades in, nothing scales',
        (tester) async {
      await tester.pumpWidget(handoff(splash: false));
      await tester.pumpWidget(handoff(splash: true));
      await tester.pump(const Duration(milliseconds: 100));
      expect(scaleOf(tester, find.byType(LaunchSplash)), 1);
      expect(scaleOf(tester, find.text('Home')), 1);
      await tester.pump(LaunchSplash.pulseFor);
      await tester.pump();
    });

    testWidgets('reduced motion hands off with a short fade, no scaling',
        (tester) async {
      Widget reduced({required bool splash}) => host(Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: LaunchSplashHandoff(
                showsSplash: splash,
                child: splash
                    ? const LaunchSplash(message: 'Starting Zap…')
                    : const Text('Home'),
              ),
            ),
          ));
      await tester.pumpWidget(reduced(splash: true));
      await tester.pump();
      await tester.pumpWidget(reduced(splash: false));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(LaunchSplash), findsOneWidget);
      expect(scaleOf(tester, find.byType(LaunchSplash)), 1);
      expect(scaleOf(tester, find.text('Home')), 1);
      await tester.pump(AppMotion.instant);
      await tester.pump();
      expect(find.byType(LaunchSplash), findsNothing);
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

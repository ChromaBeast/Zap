import 'dart:io';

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
      expect(web, contains('#$light'));
      expect(web, contains('#$dark'));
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

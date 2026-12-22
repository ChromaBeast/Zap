import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/core/theme/app_system_bars.dart';

void main() {
  test('status bar icons contrast with the background', () {
    expect(AppSystemBars.forBackground(Brightness.light).statusBarIconBrightness,
        Brightness.dark);
    expect(AppSystemBars.forBackground(Brightness.dark).statusBarIconBrightness,
        Brightness.light);
  });

  for (final (theme, expected) in [
    (AppTheme.lightTheme, AppSystemBars.darkIcons),
    (AppTheme.darkTheme, AppSystemBars.lightIcons),
  ]) {
    testWidgets('app bars and the app region follow ${theme.brightness}',
        (tester) async {
      expect(theme.appBarTheme.systemOverlayStyle, expected);
      await tester.pumpWidget(MaterialApp(
        theme: theme,
        home: const AppSystemBarsRegion(child: SizedBox()),
      ));
      final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.byType(AnnotatedRegion<SystemUiOverlayStyle>));
      expect(region.value, expected);
    });
  }
}

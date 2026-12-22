import 'package:zap/core/theme/desktop_platform.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_system_bars.dart';
import 'package:zap/core/theme/app_tokens.dart';

part 'app_theme_components.dart';
part 'app_theme_button_styles.dart';

/// Material 3 Expressive themes: Neutral surfaces, golden-ratio brand roles.
class AppTheme {
  static TextTheme bodyTextTheme(TextTheme baseTheme) =>
      baseTheme.apply(fontFamily: AppTokens.fontFamily);

  static TextStyle displayTextStyle({
    required Color color,
    double? fontSize,
    FontWeight? fontWeight,
    double? letterSpacing,
    double? height,
  }) {
    return TextStyle(
      fontFamily: AppTokens.fontFamily,
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  static TextStyle uiTextStyle({
    required Color color,
    double? fontSize,
    FontWeight? fontWeight,
    double? letterSpacing,
    double? height,
  }) {
    return TextStyle(
      fontFamily: AppTokens.fontFamily,
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  static ThemeData get lightTheme => _build(AppColorSchemes.light);

  static ThemeData get darkTheme => _build(AppColorSchemes.dark);

  static ThemeData get superDarkTheme => _build(AppColorSchemes.superDark);

  static bool isSuperDarkTheme(ThemeData theme) =>
      theme.brightness == Brightness.dark &&
      theme.scaffoldBackgroundColor == Colors.black;

  static ThemeData _build(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    final body = scheme.onSurface;
    final hint = scheme.onSurfaceVariant;
    final card = scheme.surfaceContainer;
    final sheet = scheme.surfaceContainerLow;
    final subtle = scheme.outlineVariant;

    return ThemeData(
      useMaterial3: true,
      fontFamily: AppTokens.fontFamily,
      fontFamilyFallback: AppTokens.fontFamilyFallback,
      brightness: scheme.brightness,
      colorScheme: scheme,
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
      }),
      scaffoldBackgroundColor: scheme.surface,
      cardColor: card,
      dividerColor: subtle,
      canvasColor: scheme.surface,
      shadowColor: scheme.shadow.withValues(alpha: isDark ? 0.4 : 0.15),
      splashFactory: InkSparkle.splashFactory,
      // Pointer-driven platforms get tighter controls and quicker tooltips;
      // touch platforms keep the standard Material sizing.
      visualDensity:
          isDesktopTarget ? VisualDensity.compact : VisualDensity.standard,
      tooltipTheme: isDesktopTarget
          ? const TooltipThemeData(waitDuration: Duration(milliseconds: 500))
          : null,
      textTheme: _textTheme(scheme),
      appBarTheme: _buildAppBarTheme(body, scheme.brightness),
      elevatedButtonTheme: _buildElevatedButtonTheme(scheme),
      filledButtonTheme: _buildFilledButtonTheme(scheme),
      outlinedButtonTheme: _buildOutlinedButtonTheme(scheme),
      textButtonTheme: _buildTextButtonTheme(scheme),
      cardTheme: _buildCardTheme(card: card),
      navigationBarTheme: _buildNavigationBarTheme(scheme),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
      ),
      bottomSheetTheme: _buildBottomSheetTheme(sheet),
      dialogTheme: _buildDialogTheme(scheme.surfaceContainerHigh),
      chipTheme: _buildChipTheme(
        body: body,
        inverseBody: scheme.onInverseSurface,
        card: card,
        subtle: subtle,
      ),
      inputDecorationTheme: _buildInputDecorationTheme(
        accent: scheme.primary,
        label: scheme.secondary,
        border: scheme.outline,
        fill: scheme.surfaceContainerHighest,
        hint: hint,
        error: scheme.error,
      ),
      progressIndicatorTheme: _buildProgressIndicatorTheme(
        primary: scheme.primary,
        track: scheme.secondaryContainer,
      ),
      dividerTheme: _buildDividerTheme(subtle),
    );
  }
}

/// Material 3 baseline type with Zap's Google Sans, plus the 12px floor for
/// Label Small (M3 default 11px).
TextTheme _textTheme(ColorScheme scheme) {
  final base = Typography.material2021(platform: TargetPlatform.android)
      .englishLike
      .merge(scheme.brightness == Brightness.dark
          ? Typography.material2021().white
          : Typography.material2021().black);
  return base
      .copyWith(
        labelSmall: base.labelSmall?.copyWith(fontSize: 12, height: 16 / 12),
      )
      .apply(
        fontFamily: AppTokens.fontFamily,
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      );
}

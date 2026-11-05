import 'package:zap/core/theme/desktop_platform.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

part 'app_theme_components.dart';
part 'app_theme_button_styles.dart';
part 'app_theme_foundations.dart';

class AppTheme {
  static const Color primaryColor = AppTokens.signalBlue;
  static const Color secondaryColor = AppTokens.signalAmber;
  static const Color accentTeal = AppTokens.signalGreen;
  static const Color warningColor = AppTokens.signalAmber;
  static const Color errorColor = AppTokens.signalRose;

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

  static ThemeData get lightTheme => _build(
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
      );

  static ThemeData get darkTheme => _build(
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
        darkPalette: _darkPalette,
      );

  static ThemeData get superDarkTheme => _build(
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
        darkPalette: _superDarkPalette,
      );

  static bool isSuperDarkTheme(ThemeData theme) =>
      theme.brightness == Brightness.dark &&
      theme.scaffoldBackgroundColor == _superDarkBg;

  static ThemeData _build({
    required Color primaryColor,
    required Color secondaryColor,
    _ThemePalette? darkPalette,
  }) {
    final isDark = darkPalette != null;
    final brightness = isDark ? Brightness.dark : Brightness.light;
    final bg = isDark ? darkPalette.background : _surfaceColor;
    final card = isDark ? darkPalette.card : _cardColor;
    final body = isDark ? darkPalette.textPrimary : _textPrimary;
    final hint = isDark ? darkPalette.textSecondary : _textSecondary;
    final divider = isDark ? darkPalette.divider : _dividerColor;
    final elevatedSurface =
        isDark ? darkPalette.surfaceRaised : _surfaceColorRaised;
    final accentSurface = Color.alphaBlend(
      primaryColor.withValues(alpha: isDark ? 0.08 : 0.04),
      elevatedSurface,
    );
    final accentSurfaceStrong = Color.alphaBlend(
      primaryColor.withValues(alpha: isDark ? 0.14 : 0.08),
      card,
    );
    final accentBorder = Color.alphaBlend(
      primaryColor.withValues(alpha: isDark ? 0.28 : 0.18),
      divider,
    );
    final baseScheme = ColorScheme.fromSeed(
      seedColor: primaryColor,
      primary: primaryColor,
      secondary: secondaryColor,
      tertiary: accentTeal,
      surface: isDark ? darkPalette.surface : _surfaceColor,
      error: errorColor,
      brightness: brightness,
    );
    final scheme = isDark
        ? baseScheme.copyWith(
            surface: darkPalette.surface,
            surfaceDim: darkPalette.background,
            surfaceBright: darkPalette.surfaceRaised,
            surfaceContainerLowest: darkPalette.background,
            surfaceContainerLow: accentSurface,
            surfaceContainer: accentSurface,
            surfaceContainerHigh: accentSurfaceStrong,
            surfaceContainerHighest: accentSurfaceStrong,
          )
        : baseScheme.copyWith(
            surfaceContainerLow: accentSurface,
            surfaceContainer: accentSurface,
            surfaceContainerHigh: accentSurfaceStrong,
            surfaceContainerHighest: accentSurfaceStrong,
          );

    return ThemeData(
      useMaterial3: true,
      fontFamily: AppTokens.fontFamily,
      fontFamilyFallback: AppTokens.fontFamilyFallback,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      cardColor: card,
      dividerColor: divider,
      canvasColor: bg,
      shadowColor: Colors.black.withValues(alpha: isDark ? 0.28 : 0.08),
      splashFactory: InkSparkle.splashFactory,
      // Pointer-driven platforms get tighter controls and quicker tooltips;
      // touch platforms keep the standard Material sizing.
      visualDensity:
          isDesktopTarget ? VisualDensity.compact : VisualDensity.standard,
      tooltipTheme: isDesktopTarget
          ? const TooltipThemeData(waitDuration: Duration(milliseconds: 500))
          : null,
      textTheme: bodyTextTheme(
        isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
      ).apply(bodyColor: body, displayColor: body),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        foregroundColor: body,
        titleTextStyle: displayTextStyle(
          color: body,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      elevatedButtonTheme: _buildElevatedButtonTheme(primaryColor),
      filledButtonTheme: _buildFilledButtonTheme(primaryColor),
      outlinedButtonTheme: _buildOutlinedButtonTheme(
        primaryColor,
        divider,
        backgroundColor: elevatedSurface,
      ),
      textButtonTheme: _buildTextButtonTheme(primaryColor),
      cardTheme: CardThemeData(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: accentBorder.withValues(alpha: isDark ? 0.72 : 0.9),
          ),
        ),
        color: accentSurfaceStrong,
        margin: EdgeInsets.zero,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: accentSurface,
        indicatorColor: primaryColor.withValues(alpha: isDark ? 0.24 : 0.14),
        elevation: 0,
        height: 74,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStatePropertyAll(
          uiTextStyle(
            color: body,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: accentSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.r32)),
        ),
      ),
      chipTheme: _buildChipTheme(
        primary: primaryColor,
        body: body,
        card: accentSurface,
        divider: accentBorder,
      ),
      inputDecorationTheme: _buildInputDecorationTheme(
        primary: primaryColor,
        divider: accentBorder,
        elevatedSurface: accentSurface,
        hint: hint,
      ),
      progressIndicatorTheme: _buildProgressIndicatorTheme(
        primary: primaryColor,
        divider: divider,
      ),
      dividerTheme: _buildDividerTheme(divider),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:unishare_app/app/theme/app_color.dart';

part 'app_theme_components.dart';
part 'app_theme_button_styles.dart';
part 'app_theme_foundations.dart';

class AppTheme {
  static AppColor _activeAppColor = AppColor.blue;

  static Color get primaryColor => _activeAppColor.primaryColor;
  static Color get secondaryColor => _activeAppColor.secondaryColor;
  static const Color accentTeal = Color(0xFF00B8A9);
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color errorColor = Color(0xFFE53935);

  static ThemeData get lightTheme => lightThemeFor(_activeAppColor);
  static ThemeData get darkTheme => darkThemeFor(_activeAppColor);
  static ThemeData get superDarkTheme => superDarkThemeFor(_activeAppColor);

  static void setAppColor(AppColor appColor) {
    _activeAppColor = appColor;
  }

  static ThemeData lightThemeFor(AppColor appColor) => _build(
        primaryColor: appColor.primaryColor,
        secondaryColor: appColor.secondaryColor,
      );

  static ThemeData darkThemeFor(AppColor appColor) => _build(
        primaryColor: appColor.primaryColor,
        secondaryColor: appColor.secondaryColor,
        darkPalette: _darkPalette,
      );

  static ThemeData superDarkThemeFor(AppColor appColor) => _build(
        primaryColor: appColor.primaryColor,
        secondaryColor: appColor.secondaryColor,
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
            surfaceContainerLow: darkPalette.surface,
            surfaceContainer: darkPalette.surface,
            surfaceContainerHigh: darkPalette.surfaceRaised,
            surfaceContainerHighest: darkPalette.card,
          )
        : baseScheme;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      cardColor: card,
      dividerColor: divider,
      splashFactory: InkSparkle.splashFactory,
      textTheme: GoogleFonts.manropeTextTheme(
        isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
      ).apply(bodyColor: body, displayColor: body),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        foregroundColor: body,
        titleTextStyle: GoogleFonts.manrope(
          color: body,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      elevatedButtonTheme: _buildElevatedButtonTheme(primaryColor),
      filledButtonTheme: _buildFilledButtonTheme(primaryColor),
      outlinedButtonTheme: _buildOutlinedButtonTheme(primaryColor, divider),
      textButtonTheme: _buildTextButtonTheme(primaryColor),
      cardTheme: CardThemeData(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        color: card,
        margin: EdgeInsets.zero,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: elevatedSurface,
        indicatorColor: primaryColor.withValues(alpha: isDark ? 0.22 : 0.14),
        elevation: 0,
        height: 74,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStatePropertyAll(
          GoogleFonts.manrope(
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
        backgroundColor: elevatedSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
      ),
      chipTheme: _buildChipTheme(
        primary: primaryColor,
        body: body,
        card: card,
        divider: divider,
      ),
      inputDecorationTheme: _buildInputDecorationTheme(
        primary: primaryColor,
        divider: divider,
        elevatedSurface: elevatedSurface,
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

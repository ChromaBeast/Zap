import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

part 'app_theme_components.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF135BEC);
  static const Color secondaryColor = Color(0xFF5C87F2);
  static const Color accentTeal = Color(0xFF00B8A9);
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color errorColor = Color(0xFFE53935);

  static const Color _surfaceColor = Color(0xFFF4F7FC);
  static const Color _surfaceColorRaised = Color(0xFFFBFCFF);
  static const Color _cardColor = Colors.white;
  static const Color _textPrimary = Color(0xFF121826);
  static const Color _textSecondary = Color(0xFF667085);
  static const Color _dividerColor = Color(0xFFD9E2F1);

  static const Color _darkBg = Color(0xFF0F1117);
  static const Color _darkSurface = Color(0xFF161B2A);
  static const Color _darkSurfaceRaised = Color(0xFF20283B);
  static const Color _darkCard = Color(0xFF1B2233);
  static const Color _darkTextPrimary = Color(0xFFF0F2FF);
  static const Color _darkTextSecondary = Color(0xFF8892B0);
  static const Color _darkDivider = Color(0xFF30384E);

  static const Color _superDarkBg = Color(0xFF000000);
  static const Color _superDarkSurface = Color(0xFF05070D);
  static const Color _superDarkSurfaceRaised = Color(0xFF0B1020);
  static const Color _superDarkCard = Color(0xFF101728);
  static const Color _superDarkTextPrimary = Color(0xFFF4F7FF);
  static const Color _superDarkTextSecondary = Color(0xFF9AA6C6);
  static const Color _superDarkDivider = Color(0xFF202A40);

  static const _ThemePalette _darkPalette = _ThemePalette(
    background: _darkBg,
    surface: _darkSurface,
    surfaceRaised: _darkSurfaceRaised,
    card: _darkCard,
    textPrimary: _darkTextPrimary,
    textSecondary: _darkTextSecondary,
    divider: _darkDivider,
  );

  static const _ThemePalette _superDarkPalette = _ThemePalette(
    background: _superDarkBg,
    surface: _superDarkSurface,
    surfaceRaised: _superDarkSurfaceRaised,
    card: _superDarkCard,
    textPrimary: _superDarkTextPrimary,
    textSecondary: _superDarkTextSecondary,
    divider: _superDarkDivider,
  );

  static ThemeData get lightTheme => _build();
  static ThemeData get darkTheme => _build(darkPalette: _darkPalette);
  static ThemeData get superDarkTheme => _build(darkPalette: _superDarkPalette);

  static bool isSuperDarkTheme(ThemeData theme) =>
      theme.brightness == Brightness.dark &&
      theme.scaffoldBackgroundColor == _superDarkBg;

  static ThemeData _build({_ThemePalette? darkPalette}) {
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
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.manrope(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ).copyWith(
          overlayColor: WidgetStatePropertyAll(
            Colors.white.withValues(alpha: 0.08),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.manrope(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          backgroundColor: Colors.transparent,
          minimumSize: const Size.fromHeight(54),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          side: BorderSide(color: divider),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.manrope(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          textStyle: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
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
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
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
        body: body,
        card: card,
        divider: divider,
      ),
      inputDecorationTheme: _buildInputDecorationTheme(
        divider: divider,
        elevatedSurface: elevatedSurface,
        hint: hint,
      ),
      progressIndicatorTheme: _buildProgressIndicatorTheme(divider),
      dividerTheme: _buildDividerTheme(divider),
    );
  }
}

class _ThemePalette {
  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color card;
  final Color textPrimary;
  final Color textSecondary;
  final Color divider;

  const _ThemePalette({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.card,
    required this.textPrimary,
    required this.textSecondary,
    required this.divider,
  });
}

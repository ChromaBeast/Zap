import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Brand ────────────────────────────────────────────────────────────────
  static const Color primaryColor = Color(0xFF135BEC);
  static const Color secondaryColor = Color(0xFF5C87F2);
  static const Color accentTeal = Color(0xFF00B8A9);

  // ── Light palette ─────────────────────────────────────────────────────────
  static const Color surfaceColor = Color(0xFFF7F8FD);
  static const Color cardColor = Colors.white;
  static const Color errorColor = Color(0xFFE53935);
  static const Color textPrimary = Color(0xFF1A1D26);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color dividerColor = Color(0xFFEBEDF5);

  // ── Dark palette ──────────────────────────────────────────────────────────
  static const Color darkBg = Color(0xFF0F1117);
  static const Color darkSurface = Color(0xFF171B2E);
  static const Color darkCard = Color(0xFF1E2235);
  static const Color darkTextPrimary = Color(0xFFF0F2FF);
  static const Color darkTextSecondary = Color(0xFF8892B0);
  static const Color darkDivider = Color(0xFF282D47);

  static ThemeData get lightTheme => _build(Brightness.light);
  static ThemeData get darkTheme => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? darkBg : surfaceColor;
    final card = isDark ? darkCard : cardColor;
    final body = isDark ? darkTextPrimary : textPrimary;
    final hint = isDark ? darkTextSecondary : textSecondary;
    final divider = isDark ? darkDivider : dividerColor;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: secondaryColor,
        surface: isDark ? darkSurface : surfaceColor,
        error: errorColor,
        brightness: brightness,
      ),
      scaffoldBackgroundColor: bg,
      cardColor: card,
      dividerColor: divider,
      textTheme: GoogleFonts.manropeTextTheme(
        isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
      ).apply(bodyColor: body, displayColor: body),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.manrope(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        color: card,
        margin: EdgeInsets.zero,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        indicatorColor: primaryColor.withValues(alpha: isDark ? 0.22 : 0.14),
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: errorColor, width: 1.5),
        ),
        hintStyle: GoogleFonts.manrope(
          color: hint.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}

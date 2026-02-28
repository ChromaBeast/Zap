import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';

class AppTheme {
  // ── Brand ────────────────────────────────────────────────────────────────
  static const Color _primaryColor = Color(0xFF135BEC);
  static const Color _secondaryColor = Color(0xFF5C87F2);
  static const Color _accentTeal = Color(0xFF00B8A9);

  // ── Light palette ─────────────────────────────────────────────────────────
  static const Color _surfaceColor = Color(0xFFF7F8FD);
  static const Color _cardColor = Colors.white;
  static const Color _errorColor = Color(0xFFE53935);
  static const Color _textPrimary = Color(0xFF1A1D26);
  static const Color _textSecondary = Color(0xFF6C757D);
  static const Color _dividerColor = Color(0xFFEBEDF5);

  // ── Dark palette ──────────────────────────────────────────────────────────
  static const Color _darkBg = Color(0xFF0F1117);
  static const Color _darkSurface = Color(0xFF171B2E);
  static const Color _darkCard = Color(0xFF1E2235);
  static const Color _darkTextPrimary = Color(0xFFF0F2FF);
  static const Color _darkTextSecondary = Color(0xFF8892B0);
  static const Color _darkDivider = Color(0xFF282D47);

  // ── Dynamic Getters ───────────────────────────────────────────────────────
  static bool get _isDark => Get.isDarkMode;

  static Color get primaryColor => _primaryColor;
  static Color get secondaryColor => _secondaryColor;
  static Color get accentTeal => _accentTeal;

  static Color get surfaceColor => _isDark ? _darkBg : _surfaceColor;
  static Color get cardColor => _isDark ? _darkCard : _cardColor;
  static Color get errorColor => _isDark ? _errorColor : _errorColor;
  static Color get textPrimary => _isDark ? _darkTextPrimary : _textPrimary;
  static Color get textSecondary =>
      _isDark ? _darkTextSecondary : _textSecondary;
  static Color get dividerColor => _isDark ? _darkDivider : _dividerColor;
  static Color get iconBackgroundColor =>
      primaryColor.withValues(alpha: _isDark ? 0.22 : 0.1);

  static ThemeData get lightTheme => _build(Brightness.light);
  static ThemeData get darkTheme => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? _darkBg : _surfaceColor;
    final card = isDark ? _darkCard : _cardColor;
    final body = isDark ? _darkTextPrimary : _textPrimary;
    final hint = isDark ? _darkTextSecondary : _textSecondary;
    final divider = isDark ? _darkDivider : _dividerColor;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: secondaryColor,
        surface: isDark ? _darkSurface : _surfaceColor,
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
          borderSide: BorderSide(color: primaryColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: errorColor, width: 1.5),
        ),
        hintStyle: GoogleFonts.manrope(
          color: hint.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}

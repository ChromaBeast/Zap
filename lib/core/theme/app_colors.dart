import 'package:flutter/material.dart';

class AppColors {
  // Brand
  static const Color primary = Color(0xFF5B5FEF); // Electric indigo
  static const Color primaryLight = Color(0xFFEEEFFF);
  static const Color accent = Color(0xFF00D4A4); // Teal spark (transfer progress)

  // Semantic
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Light Neutrals
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF4F5FF); // Tinted cards
  static const Color border = Color(0xFFE5E7EB);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textDisabled = Color(0xFFD1D5DB);

  // Dark Neutrals
  static const Color darkSurface = Color(0xFF0F172A); // Slate 900
  static const Color darkSurfaceAlt = Color(0xFF1E293B); // Slate 800
  static const Color darkBorder = Color(0xFF334155); // Slate 700
  static const Color darkTextPrimary = Color(0xFFF8FAFC); // Slate 50
  static const Color darkTextSecondary = Color(0xFF94A3B8); // Slate 400
  static const Color darkTextDisabled = Color(0xFF475569); // Slate 600

  // Dynamic colors helper
  static Color getSurface(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkSurface : surface;

  static Color getSurfaceAlt(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkSurfaceAlt : surfaceAlt;

  static Color getBorder(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBorder : border;

  static Color getTextPrimary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkTextPrimary : textPrimary;

  static Color getTextSecondary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkTextSecondary : textSecondary;

  static Color getTextDisabled(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkTextDisabled : textDisabled;
}

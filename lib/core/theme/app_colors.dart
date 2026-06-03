import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class AppColors {
  // Brand anchors
  static const Color primary = ZapTokens.primary;
  static const Color accent = ZapTokens.primaryDark;
  static const Color accentLight = Color(0x1A00E5FF);

  // Semantics
  static const Color success = ZapTokens.success;
  static const Color warning = ZapTokens.warning;
  static const Color error = ZapTokens.error;
  static const Color info = ZapTokens.info;

  // Structural neutrals (light)
  static const Color background = ZapTokens.lightSurface;
  static const Color surface = ZapTokens.lightSurfaceCard;
  static const Color surfaceAlt = ZapTokens.lightSurfaceElevated;
  static const Color border = ZapTokens.lightBorder;

  // Typography engine (light)
  static const Color textPrimary = ZapTokens.lightOnSurface;
  static const Color textSecondary = ZapTokens.lightOnSurfaceMuted;
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textDisabled = Color(0xFFCBD5E1);

  // Dark neutrals
  static const Color darkBackground = ZapTokens.surface;
  static const Color darkSurface = ZapTokens.surfaceCard;
  static const Color darkSurfaceAlt = ZapTokens.surfaceElevated;
  static const Color darkBorder = ZapTokens.border;
  static const Color darkTextPrimary = ZapTokens.onSurface;
  static const Color darkTextSecondary = ZapTokens.onSurfaceMuted;
  static const Color darkTextMuted = Color(0xFF6F6F90);
  static const Color darkTextDisabled = Color(0xFF50506D);

  // Dynamic colors helper
  static Color getBackground(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkBackground
          : background;

  static Color getSurface(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkSurface : surface;

  static Color getSurfaceAlt(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkSurfaceAlt
          : surfaceAlt;

  static Color getBorder(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBorder : border;

  static Color getTextPrimary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkTextPrimary
          : textPrimary;

  static Color getTextSecondary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkTextSecondary
          : textSecondary;

  static Color getTextMuted(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkTextMuted
          : textMuted;

  static Color getTextDisabled(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkTextDisabled
          : textDisabled;
}

import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';
import 'package:zap/app/theme/app_color.dart';

class AppTheme {
  static AppColor _activeAppColor = AppColor.blue;
  static void setAppColor(AppColor appColor) {
    _activeAppColor = appColor;
  }

  static ThemeData get lightTheme => _buildTheme(Brightness.light, _activeAppColor.primaryColor);
  static ThemeData get darkTheme => _buildTheme(Brightness.dark, _activeAppColor.primaryColor);

  static ThemeData lightThemeFor(Color primaryColor) => _buildTheme(Brightness.light, primaryColor);
  static ThemeData darkThemeFor(Color primaryColor) => _buildTheme(Brightness.dark, primaryColor);
  static ThemeData superDarkThemeFor(Color primaryColor) => _buildTheme(Brightness.dark, primaryColor, pureBlack: true);

  static ThemeData _buildTheme(Brightness brightness, Color primaryColor, {bool pureBlack = false}) {
    final isDark = brightness == Brightness.dark;
    final secondaryColor = AppColors.accent;

    final bg = pureBlack
        ? const Color(0xFF020617) // Pure midnight black
        : (isDark ? AppColors.darkSurface : AppColors.surface);
    final scaffoldBg = pureBlack
        ? const Color(0xFF0B0F19)
        : (isDark ? AppColors.darkSurfaceAlt : AppColors.surfaceAlt);
    final text = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final border = isDark ? AppColors.darkBorder : AppColors.border;

    final baseTheme = isDark ? ThemeData.dark() : ThemeData.light();

    return baseTheme.copyWith(
      brightness: brightness,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: scaffoldBg,
      cardColor: bg,
      dividerColor: border,
      shadowColor: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: secondaryColor,
        surface: bg,
        error: AppColors.error,
        brightness: brightness,
      ),
      textTheme: TextTheme(
        displayLarge: AppTextStyles.displayLarge.copyWith(color: text),
        titleLarge: AppTextStyles.titleLarge.copyWith(color: text),
        titleMedium: AppTextStyles.titleMedium.copyWith(color: text),
        bodyLarge: AppTextStyles.bodyLarge.copyWith(color: text),
        bodyMedium: AppTextStyles.bodyMedium.copyWith(color: text),
        labelLarge: AppTextStyles.labelLarge.copyWith(color: text),
        labelSmall: AppTextStyles.labelSmall.copyWith(color: text),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: text),
        titleTextStyle: AppTextStyles.titleLarge.copyWith(color: text),
      ),
      cardTheme: CardThemeData(
        color: bg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
          borderSide: BorderSide(color: border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
          borderSide: BorderSide(color: border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
        labelStyle: AppTextStyles.bodyMedium.copyWith(
          color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
        ),
        hintStyle: AppTextStyles.bodyMedium.copyWith(
          color: isDark ? AppColors.darkTextDisabled : AppColors.textDisabled,
        ),
      ),
    );
  }
}

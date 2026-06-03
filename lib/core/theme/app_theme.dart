import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';
import 'package:zap/app/theme/app_color.dart';

class AppTheme {
  static AppColor _activeAppColor = AppColor.indigo;
  static void setAppColor(AppColor appColor) {
    _activeAppColor = appColor;
  }

  static ThemeData get lightTheme => _buildTheme(Brightness.light);
  static ThemeData get darkTheme => _buildTheme(Brightness.dark);

  static ThemeData lightThemeFor(Color primaryColor) =>
      _buildTheme(Brightness.light, overridePrimary: primaryColor);
  static ThemeData darkThemeFor(Color primaryColor) =>
      _buildTheme(Brightness.dark, overridePrimary: primaryColor);
  static ThemeData superDarkThemeFor(Color primaryColor) =>
      _buildTheme(Brightness.dark,
          overridePrimary: primaryColor, pureBlack: true);

  static ThemeData _buildTheme(Brightness brightness,
      {Color? overridePrimary, bool pureBlack = false}) {
    final isDark = brightness == Brightness.dark;

    final bg = pureBlack
        ? const Color(0xFF000000)
        : (isDark ? AppColors.darkBackground : AppColors.background);
    final surface = isDark ? AppColors.darkSurface : AppColors.surface;
    final border = isDark ? AppColors.darkBorder : AppColors.border;
    final text = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final primaryColor = overridePrimary ?? _activeAppColor.primaryColor;
    final accentColor = AppColors.accent;

    final baseTheme = isDark ? ThemeData.dark() : ThemeData.light();

    return baseTheme.copyWith(
      brightness: brightness,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: bg,
      cardColor: surface,
      dividerColor: border,
      shadowColor: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: accentColor,
        surface: surface,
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
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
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
          borderSide: BorderSide(color: primaryColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
        labelStyle: AppTextStyles.bodyMedium.copyWith(
          color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
        ),
        hintStyle: AppTextStyles.bodyMedium.copyWith(
          color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
        ),
      ),
    );
  }
}

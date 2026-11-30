import 'package:zap/core/theme/desktop_platform.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

part 'app_theme_components.dart';
part 'app_theme_button_styles.dart';
part 'app_theme_foundations.dart';

/// Material 3 Expressive themes with the Neutral colour scheme.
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

  static ThemeData get lightTheme => _build(_neutralScheme(Brightness.light));

  static ThemeData get darkTheme => _build(_neutralScheme(Brightness.dark));

  static ThemeData get superDarkTheme => _build(_superDarkScheme());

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
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        foregroundColor: body,
        titleTextStyle: AppTokens.displayMd.copyWith(color: body),
      ),
      elevatedButtonTheme: _buildElevatedButtonTheme(scheme),
      filledButtonTheme: _buildFilledButtonTheme(scheme),
      outlinedButtonTheme: _buildOutlinedButtonTheme(scheme),
      textButtonTheme: _buildTextButtonTheme(scheme),
      cardTheme: CardThemeData(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.r20),
          side: BorderSide(color: subtle),
        ),
        color: card,
        margin: EdgeInsets.zero,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
        elevation: 0,
        height: 80,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => uiTextStyle(
            color: states.contains(WidgetState.selected) ? body : hint,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
          ),
        ),
      ),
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

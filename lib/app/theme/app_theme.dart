import 'package:zap/core/theme/desktop_platform.dart';
import 'package:material_ui/material_ui.dart';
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

  // Light uses the deep blue so primary text/links pass AA on light surfaces;
  // dark keeps signalBlue (≥4.8:1 on dark) with a dark onPrimary.
  static ThemeData get lightTheme => _build(
        primaryColor: AppTokens.primaryDark,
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
    final raised = isDark ? darkPalette.surfaceRaised : _surfaceColorRaised;
    // Design surfaces: neutral cards, white (or raised) sheets/dialogs,
    // sunken inputs and hairline subtle borders.
    final elevated = isDark ? darkPalette.surfaceRaised : Colors.white;
    final sunken = isDark ? const Color(0xFF080807) : _surfaceColorRaised;
    final subtle = isDark ? const Color(0xFF2C2B27) : const Color(0xFFE4E0D7);
    final danger = isDark ? AppTokens.signalRose : AppTokens.dangerStrong;
    final accentTint = Color.alphaBlend(
      primaryColor.withValues(alpha: isDark ? 0.18 : 0.10),
      elevated,
    );
    final baseScheme = ColorScheme.fromSeed(
      seedColor: primaryColor,
      primary: primaryColor,
      onPrimary: isDark ? AppTokens.onSignalBlue : Colors.white,
      secondary: secondaryColor,
      tertiary: accentTeal,
      surface: isDark ? darkPalette.surface : _surfaceColor,
      error: danger,
      brightness: brightness,
    );
    final scheme = baseScheme.copyWith(
      surface: isDark ? darkPalette.surface : _surfaceColor,
      surfaceDim: bg,
      surfaceBright: raised,
      surfaceContainerLowest: bg,
      surfaceContainerLow: card,
      surfaceContainer: card,
      surfaceContainerHigh: raised,
      surfaceContainerHighest: raised,
      outline: divider,
      outlineVariant: subtle,
      primaryContainer: accentTint,
      onPrimaryContainer: isDark ? AppTokens.signalBlue : AppTokens.primaryDark,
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
      elevatedButtonTheme: _buildElevatedButtonTheme(AppTokens.primaryDark),
      filledButtonTheme: _buildFilledButtonTheme(AppTokens.primaryDark),
      outlinedButtonTheme: _buildOutlinedButtonTheme(
        foreground: body,
        border: divider,
        background: card,
      ),
      textButtonTheme: _buildTextButtonTheme(primaryColor),
      cardTheme: CardThemeData(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: subtle),
        ),
        color: card,
        margin: EdgeInsets.zero,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: elevated,
        indicatorColor: accentTint,
        elevation: 0,
        height: 80,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => uiTextStyle(
            color: states.contains(WidgetState.selected) ? body : hint,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w400,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppTokens.primaryDark,
        foregroundColor: Colors.white,
      ),
      bottomSheetTheme: _buildBottomSheetTheme(elevated),
      dialogTheme: _buildDialogTheme(elevated),
      chipTheme: _buildChipTheme(
        body: body,
        inverseBody: bg,
        card: card,
        subtle: subtle,
      ),
      inputDecorationTheme: _buildInputDecorationTheme(
        accent: isDark ? AppTokens.signalBlue : primaryColor,
        border: divider,
        fill: sunken,
        hint: isDark ? AppTokens.inkTerDk : AppTokens.inkTertiary,
        error: danger,
      ),
      progressIndicatorTheme: _buildProgressIndicatorTheme(
        primary: AppTokens.signalBlue,
        track: raised,
      ),
      dividerTheme: _buildDividerTheme(subtle),
    );
  }
}

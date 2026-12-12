part of 'app_theme.dart';

// M3 Expressive buttons: fully round, 52px medium height, Title Medium label.
const double _buttonHeight = 52;

TextStyle _buttonLabel([double size = 16]) => TextStyle(
      fontFamily: AppTokens.fontFamily,
      fontSize: size,
      fontWeight: FontWeight.w500,
      letterSpacing: size >= 16 ? 0.15 : 0.1,
    );

/// Elevated: surface-container-low fill with a primary label.
ElevatedButtonThemeData _buildElevatedButtonTheme(ColorScheme scheme) {
  return ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: scheme.surfaceContainerLow,
      foregroundColor: scheme.primary,
      elevation: 1,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      minimumSize: const Size.fromHeight(_buttonHeight),
      shape: const StadiumBorder(),
      textStyle: _buttonLabel(),
    ),
  );
}

/// Filled: primary fill, on-primary label (AA in both brightnesses).
FilledButtonThemeData _buildFilledButtonTheme(ColorScheme scheme) {
  return FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      minimumSize: const Size.fromHeight(_buttonHeight),
      shape: const StadiumBorder(),
      textStyle: _buttonLabel(),
    ),
  );
}

/// Outlined: transparent fill, outline border, on-surface-variant label.
OutlinedButtonThemeData _buildOutlinedButtonTheme(ColorScheme scheme) {
  return OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: scheme.onSurfaceVariant,
      backgroundColor: Colors.transparent,
      minimumSize: const Size.fromHeight(_buttonHeight),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      side: BorderSide(color: scheme.outlineVariant),
      shape: const StadiumBorder(),
      textStyle: _buttonLabel(),
    ),
  );
}

/// Text: secondary label (golden Light on dark, Dark on light), which stays
/// AA on every surface, dialogs included; no fill until hovered/pressed.
TextButtonThemeData _buildTextButtonTheme(ColorScheme scheme) {
  return TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: scheme.secondary,
      backgroundColor: Colors.transparent,
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      textStyle: _buttonLabel(14),
      shape: const StadiumBorder(),
    ),
  );
}

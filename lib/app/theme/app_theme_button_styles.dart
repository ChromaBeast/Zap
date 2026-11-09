part of 'app_theme.dart';

// Button metrics from the design system: 52px tall, 16 radius, 15/600 label.
const double _buttonHeight = 52;
const double _buttonRadius = 16;

TextStyle _buttonLabel([double size = 15]) => TextStyle(
      fontFamily: AppTokens.fontFamily,
      fontSize: size,
      fontWeight: FontWeight.w600,
    );

/// Filled primary actions always use the deep blue so white labels stay AA
/// (6:1) in both light and dark themes.
ElevatedButtonThemeData _buildElevatedButtonTheme(Color fill) {
  return ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: fill,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      minimumSize: const Size.fromHeight(_buttonHeight),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_buttonRadius),
      ),
      textStyle: _buttonLabel(),
    ).copyWith(
      overlayColor: WidgetStatePropertyAll(
        Colors.black.withValues(alpha: 0.08),
      ),
    ),
  );
}

FilledButtonThemeData _buildFilledButtonTheme(Color fill) {
  return FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: fill,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      minimumSize: const Size.fromHeight(_buttonHeight),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_buttonRadius),
      ),
      textStyle: _buttonLabel(),
    ),
  );
}

/// Secondary: neutral surface, default border, primary-ink label.
OutlinedButtonThemeData _buildOutlinedButtonTheme({
  required Color foreground,
  required Color border,
  required Color background,
}) {
  return OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: foreground,
      backgroundColor: background,
      minimumSize: const Size.fromHeight(_buttonHeight),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      side: BorderSide(color: border),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_buttonRadius),
      ),
      textStyle: _buttonLabel(),
    ),
  );
}

/// Ghost: accent label, no fill until hovered/pressed.
TextButtonThemeData _buildTextButtonTheme(Color accent) {
  return TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: accent,
      backgroundColor: Colors.transparent,
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      textStyle: _buttonLabel(14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}

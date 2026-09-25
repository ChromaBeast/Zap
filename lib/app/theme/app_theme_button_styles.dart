part of 'app_theme.dart';

ElevatedButtonThemeData _buildElevatedButtonTheme(Color primaryColor) {
  return ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      minimumSize: const Size.fromHeight(54),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      textStyle: TextStyle(
        fontFamily: AppTokens.fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
    ).copyWith(
      overlayColor: WidgetStatePropertyAll(
        Colors.white.withValues(alpha: 0.08),
      ),
    ),
  );
}

FilledButtonThemeData _buildFilledButtonTheme(Color primaryColor) {
  return FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(54),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      textStyle: TextStyle(
        fontFamily: AppTokens.fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

OutlinedButtonThemeData _buildOutlinedButtonTheme(
  Color primaryColor,
  Color divider, {
  Color? backgroundColor,
}) {
  return OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: primaryColor,
      backgroundColor: backgroundColor ?? divider.withValues(alpha: 0.08),
      minimumSize: const Size.fromHeight(54),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      side: BorderSide(color: divider.withValues(alpha: 0.92)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      textStyle: TextStyle(
        fontFamily: AppTokens.fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

TextButtonThemeData _buildTextButtonTheme(Color primaryColor) {
  return TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: primaryColor,
      backgroundColor: primaryColor.withValues(alpha: 0.04),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      textStyle: TextStyle(
        fontFamily: AppTokens.fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    ),
  );
}

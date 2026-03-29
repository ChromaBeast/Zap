part of 'app_theme.dart';

ChipThemeData _buildChipTheme({
  required Color primary,
  required Color body,
  required Color card,
  required Color divider,
}) {
  return ChipThemeData(
    backgroundColor: card,
    selectedColor: primary.withValues(alpha: 0.12),
    disabledColor: divider,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    side: BorderSide(color: divider.withValues(alpha: 0.9)),
    labelStyle: GoogleFonts.manrope(
      color: body,
      fontWeight: FontWeight.w700,
    ),
    secondaryLabelStyle: GoogleFonts.manrope(
      color: primary,
      fontWeight: FontWeight.w700,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    ),
  );
}

InputDecorationTheme _buildInputDecorationTheme({
  required Color primary,
  required Color divider,
  required Color elevatedSurface,
  required Color hint,
}) {
  return InputDecorationTheme(
    filled: true,
    fillColor: elevatedSurface,
    contentPadding: const EdgeInsets.all(16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: divider),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: divider),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: AppTheme.errorColor, width: 1.5),
    ),
    hintStyle: GoogleFonts.manrope(
      color: hint.withValues(alpha: 0.7),
    ),
  );
}

ProgressIndicatorThemeData _buildProgressIndicatorTheme({
  required Color primary,
  required Color divider,
}) {
  return ProgressIndicatorThemeData(
    color: primary,
    linearTrackColor: divider.withValues(alpha: 0.45),
  );
}

DividerThemeData _buildDividerTheme(Color divider) {
  return DividerThemeData(
    color: divider.withValues(alpha: 0.7),
    thickness: 1,
    space: 1,
  );
}

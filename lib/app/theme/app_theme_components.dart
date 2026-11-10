part of 'app_theme.dart';

/// Filter chips: neutral pill; selected = inverted ink for colour-independent
/// selection.
ChipThemeData _buildChipTheme({
  required Color body,
  required Color inverseBody,
  required Color card,
  required Color subtle,
}) {
  return ChipThemeData(
    backgroundColor: card,
    selectedColor: body,
    disabledColor: subtle,
    checkmarkColor: inverseBody,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    side: BorderSide(color: subtle),
    labelStyle: TextStyle(
      fontFamily: AppTokens.fontFamily,
      fontSize: 13,
      color: body,
      fontWeight: FontWeight.w500,
    ),
    secondaryLabelStyle: TextStyle(
      fontFamily: AppTokens.fontFamily,
      fontSize: 13,
      color: inverseBody,
      fontWeight: FontWeight.w500,
    ),
    shape: const StadiumBorder(),
  );
}

/// Inputs: 52px field, 16 radius, sunken fill, 2px accent focus ring.
InputDecorationTheme _buildInputDecorationTheme({
  required Color accent,
  required Color border,
  required Color fill,
  required Color hint,
  required Color error,
}) {
  OutlineInputBorder outline(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecorationTheme(
    filled: true,
    fillColor: fill,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: outline(border),
    enabledBorder: outline(border),
    focusedBorder: outline(accent, 2),
    errorBorder: outline(error, 2),
    focusedErrorBorder: outline(error, 2),
    hintStyle: TextStyle(fontFamily: AppTokens.fontFamily, color: hint),
    errorStyle: TextStyle(fontFamily: AppTokens.fontFamily, color: error),
  );
}

ProgressIndicatorThemeData _buildProgressIndicatorTheme({
  required Color primary,
  required Color track,
}) {
  return ProgressIndicatorThemeData(
    color: primary,
    linearTrackColor: track,
    linearMinHeight: 6,
    borderRadius: BorderRadius.circular(999),
  );
}

DividerThemeData _buildDividerTheme(Color subtle) {
  return DividerThemeData(color: subtle, thickness: 1, space: 1);
}

/// Sheets and dialogs sit on the elevated surface with the design radii.
BottomSheetThemeData _buildBottomSheetTheme(Color elevated) {
  return BottomSheetThemeData(
    backgroundColor: elevated,
    surfaceTintColor: Colors.transparent,
    showDragHandle: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
  );
}

DialogThemeData _buildDialogTheme(Color elevated) {
  return DialogThemeData(
    backgroundColor: elevated,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
  );
}

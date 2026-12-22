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
      fontSize: 14,
      color: body,
      fontWeight: FontWeight.w500,
    ),
    secondaryLabelStyle: TextStyle(
      fontFamily: AppTokens.fontFamily,
      fontSize: 14,
      color: inverseBody,
      fontWeight: FontWeight.w500,
    ),
    shape: const StadiumBorder(),
  );
}

/// Inputs: 52px field, 16 radius, sunken fill, 2px accent focus ring.
InputDecorationTheme _buildInputDecorationTheme({
  required Color accent,
  required Color label,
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
    // Main is 3:1 for the focus border but under AA for small label text on
    // the raised dark fill, so the floating label takes the secondary role.
    floatingLabelStyle: WidgetStateTextStyle.resolveWith(
      (states) => TextStyle(
        fontFamily: AppTokens.fontFamily,
        color: states.contains(WidgetState.error)
            ? error
            : states.contains(WidgetState.focused)
                ? label
                : hint,
      ),
    ),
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

AppBarTheme _buildAppBarTheme(Color body, Brightness brightness) {
  return AppBarTheme(
    backgroundColor: Colors.transparent,
    // A transparent bar would otherwise read as dark and set light icons.
    systemOverlayStyle: AppSystemBars.forBackground(brightness),
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    scrolledUnderElevation: 0,
    foregroundColor: body,
    titleTextStyle: AppTokens.displayMd.copyWith(color: body),
  );
}

CardThemeData _buildCardTheme({required Color card}) {
  return CardThemeData(
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    // Soft filled cards with no outline, matching the home cards.
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTokens.r20),
    ),
    color: card,
    margin: EdgeInsets.zero,
  );
}

NavigationBarThemeData _buildNavigationBarTheme(ColorScheme scheme) {
  final body = scheme.onSurface;
  final hint = scheme.onSurfaceVariant;
  return NavigationBarThemeData(
    backgroundColor: scheme.surfaceContainer,
    // The brand blue container marks the current tab, with its own ink.
    indicatorColor: scheme.primaryContainer,
    iconTheme: WidgetStateProperty.resolveWith(
      (states) => IconThemeData(
        color: states.contains(WidgetState.selected)
            ? scheme.onPrimaryContainer
            : hint,
      ),
    ),
    elevation: 0,
    height: 80,
    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) => AppTheme.uiTextStyle(
        color: states.contains(WidgetState.selected) ? body : hint,
        fontSize: 12,
        fontWeight: states.contains(WidgetState.selected)
            ? FontWeight.w600
            : FontWeight.w500,
      ),
    ),
  );
}

import 'package:material_ui/material_ui.dart';

/// The single source of Zap's colour roles.
///
/// Every scheme is generated once from [seed] with the Material 3 Neutral
/// variant, the same call that produced the colour variables in the `zap`
/// Figma file. Theme data reads these schemes, and so does any surface that
/// must stay one brightness whatever the app theme (camera overlay, media
/// viewer, QR code). Never copy a role's value into a colour literal: read it
/// from `Theme.of(context).colorScheme` or, for fixed surfaces, from here.
class AppColorSchemes {
  const AppColorSchemes._();

  /// Seed for the Neutral scheme (Zap's original signal blue).
  static const Color seed = Color(0xFF3D8EFF);

  static final ColorScheme light = _neutral(Brightness.light);

  static final ColorScheme dark = _neutral(Brightness.dark);

  /// The dark scheme with every surface stepped one tone darker, ending on
  /// true black for OLED screens.
  static final ColorScheme superDark = dark.copyWith(
    surface: Colors.black,
    surfaceDim: Colors.black,
    surfaceContainerLowest: Colors.black,
    surfaceContainerLow: dark.surfaceContainerLowest,
    surfaceContainer: dark.surface,
    surfaceContainerHigh: dark.surfaceContainerLow,
    surfaceContainerHighest: dark.surfaceContainer,
  );

  static ColorScheme _neutral(Brightness brightness) => ColorScheme.fromSeed(
        seedColor: seed,
        brightness: brightness,
        dynamicSchemeVariant: DynamicSchemeVariant.neutral,
      );
}

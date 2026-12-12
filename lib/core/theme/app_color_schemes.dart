import 'package:material_ui/material_ui.dart';

/// Zap's four brand colours, built from one colour with the golden ratio.
///
/// The rule, in HSB:
/// - [main]: the brand colour itself (Zap's signal blue).
/// - [accent]: hue minus the golden angle (137.5°), same saturation,
///   brightness 95%. A contrasting highlight that still belongs to [main].
/// - [light]: same hue, saturation × 0.382, brightness 81%. Soft fills.
/// - [dark]: same hue and saturation, brightness × 0.382. Ink on fills.
///
/// Two more shades take the rule's own step (brightness × 0.618) to keep
/// text at WCAG AA where the four alone can't: [ink] for text on [main] and
/// [accent] fills, and [mainDeep] for Main as text on light surfaces.
/// `test/core/theme/app_golden_palette_test.dart` re-derives every value, so
/// change [main] there and here together.
class AppGoldenPalette {
  const AppGoldenPalette._();

  /// 0.382, the golden ratio conjugate (1 − 0.618).
  static const double minor = 0.382;

  /// 0.618, the golden ratio's reciprocal.
  static const double major = 0.618;

  /// 137.5°, the golden angle.
  static const double goldenAngle = 137.5;

  /// H 215°, S 76%, B 100%.
  static const Color main = Color(0xFF3D8EFF);

  /// H 77.5°, S 76%, B 95%.
  static const Color accent = Color(0xFFBDF23A);

  /// H 215°, S 29%, B 81%.
  static const Color light = Color(0xFF93ACCF);

  /// H 215°, S 76%, B 38%.
  static const Color dark = Color(0xFF173661);

  /// [dark] with brightness × 0.618 (B 24%): text on [main] (5.0:1) and on
  /// [accent] (12.1:1).
  static const Color ink = Color(0xFF0E223C);

  /// [main] with brightness × 0.618 (B 62%): Main as text on light surfaces
  /// (6.7:1) and as a fill under white text (7.1:1).
  static const Color mainDeep = Color(0xFF26589E);

  /// [accent] with brightness × 0.382 (B 36%): Accent as text on light
  /// surfaces (7.4:1 on white).
  static const Color accentDeep = Color(0xFF485D16);
}

/// The single source of Zap's colour roles.
///
/// Surfaces, outlines and error roles are generated once from [seed] with the
/// Material 3 Neutral variant, the same call that produced the colour
/// variables in the `zap` Figma file. The brand roles (primary, secondary,
/// tertiary and their containers) come from [AppGoldenPalette]. Theme data
/// reads these schemes, and so does any surface that must stay one brightness
/// whatever the app theme (camera overlay, media viewer, QR code). Never copy
/// a role's value into a colour literal: read it from
/// `Theme.of(context).colorScheme` or, for fixed surfaces, from here.
class AppColorSchemes {
  const AppColorSchemes._();

  /// Seed for the Neutral scheme: the golden palette's Main.
  static const Color seed = AppGoldenPalette.main;

  /// Light: Main deep for primary text and fills, Light containers with Dark
  /// ink, Dark for secondary text, Accent highlights with Dark ink.
  static final ColorScheme light = _neutral(Brightness.light).copyWith(
    primary: AppGoldenPalette.mainDeep,
    onPrimary: Colors.white,
    primaryContainer: AppGoldenPalette.light,
    onPrimaryContainer: AppGoldenPalette.dark,
    secondary: AppGoldenPalette.dark,
    onSecondary: Colors.white,
    secondaryContainer: AppGoldenPalette.light,
    onSecondaryContainer: AppGoldenPalette.dark,
    tertiary: AppGoldenPalette.accentDeep,
    onTertiary: Colors.white,
    tertiaryContainer: AppGoldenPalette.accent,
    onTertiaryContainer: AppGoldenPalette.dark,
    // On the dark inverse surface (snack bars): Light is 5.6:1, Main only 4:1.
    inversePrimary: AppGoldenPalette.light,
    surfaceTint: AppGoldenPalette.mainDeep,
  );

  /// Dark: Main fills with Ink labels, Dark containers with Light ink, Light
  /// for secondary text, Accent highlights with Dark ink.
  static final ColorScheme dark = _neutral(Brightness.dark).copyWith(
    primary: AppGoldenPalette.main,
    onPrimary: AppGoldenPalette.ink,
    primaryContainer: AppGoldenPalette.dark,
    onPrimaryContainer: AppGoldenPalette.light,
    secondary: AppGoldenPalette.light,
    onSecondary: AppGoldenPalette.dark,
    secondaryContainer: AppGoldenPalette.dark,
    onSecondaryContainer: AppGoldenPalette.light,
    tertiary: AppGoldenPalette.accent,
    onTertiary: AppGoldenPalette.dark,
    tertiaryContainer: AppGoldenPalette.accent,
    onTertiaryContainer: AppGoldenPalette.dark,
    inversePrimary: AppGoldenPalette.mainDeep,
    surfaceTint: AppGoldenPalette.main,
  );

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

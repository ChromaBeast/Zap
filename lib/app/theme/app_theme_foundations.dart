part of 'app_theme.dart';

/// Material 3 Neutral scheme seeded from [AppTokens.seed]. The same call
/// generated the colour variables in the `zap` Figma file.
ColorScheme _neutralScheme(Brightness brightness) => ColorScheme.fromSeed(
      seedColor: AppTokens.seed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.neutral,
    );

/// Super dark: the dark Neutral scheme with every surface stepped one tone
/// darker, ending on true black for OLED screens.
ColorScheme _superDarkScheme() {
  final dark = _neutralScheme(Brightness.dark);
  return dark.copyWith(
    surface: Colors.black,
    surfaceDim: Colors.black,
    surfaceContainerLowest: Colors.black,
    surfaceContainerLow: dark.surfaceContainerLowest,
    surfaceContainer: dark.surface,
    surfaceContainerHigh: dark.surfaceContainerLow,
    surfaceContainerHighest: dark.surfaceContainer,
  );
}

/// Material 3 baseline type with Zap's Google Sans, plus the 12px floor for
/// Label Small (M3 default 11px).
TextTheme _textTheme(ColorScheme scheme) {
  final base = Typography.material2021(platform: TargetPlatform.android)
      .englishLike
      .merge(scheme.brightness == Brightness.dark
          ? Typography.material2021().white
          : Typography.material2021().black);
  return base
      .copyWith(
        labelSmall: base.labelSmall?.copyWith(fontSize: 12, height: 16 / 12),
      )
      .apply(
        fontFamily: AppTokens.fontFamily,
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      );
}

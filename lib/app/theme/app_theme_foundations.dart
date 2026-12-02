part of 'app_theme.dart';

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

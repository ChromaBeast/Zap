import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_theme.dart';

/// Theme facade for the Zap design system.
///
/// Props: light and dark `ThemeData` variants wired to Zap tokens.
///
/// Example:
/// ```dart
/// MaterialApp(theme: ZapTheme.light, darkTheme: ZapTheme.dark)
/// ```
class ZapTheme {
  const ZapTheme._();

  static ThemeData get light => AppTheme.lightTheme;
  static ThemeData get dark => AppTheme.darkTheme;
}

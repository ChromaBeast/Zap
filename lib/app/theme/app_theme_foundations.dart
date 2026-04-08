part of 'app_theme.dart';

const _surfaceColor = Color(0xFFF1F7FF);
const _surfaceColorRaised = Color(0xFFF9FCFF);
const _cardColor = Color(0xFFFFFFFF);
const _textPrimary = Color(0xFF091224);
const _textSecondary = Color(0xFF53657E);
const _dividerColor = Color(0xFFD0DCF2);

const _darkBg = Color(0xFF050914);
const _darkSurface = Color(0xFF0B1222);
const _darkSurfaceRaised = Color(0xFF121B31);
const _darkCard = Color(0xFF10192E);
const _darkTextPrimary = Color(0xFFF2FBFF);
const _darkTextSecondary = Color(0xFF8CA3C5);
const _darkDivider = Color(0xFF22314D);

const _superDarkBg = Color(0xFF02040A);
const _superDarkSurface = Color(0xFF060D18);
const _superDarkSurfaceRaised = Color(0xFF0D1527);
const _superDarkCard = Color(0xFF101A31);
const _superDarkTextPrimary = Color(0xFFF5FCFF);
const _superDarkTextSecondary = Color(0xFF94AACE);
const _superDarkDivider = Color(0xFF1E2D48);

const _darkPalette = _ThemePalette(
  background: _darkBg,
  surface: _darkSurface,
  surfaceRaised: _darkSurfaceRaised,
  card: _darkCard,
  textPrimary: _darkTextPrimary,
  textSecondary: _darkTextSecondary,
  divider: _darkDivider,
);

const _superDarkPalette = _ThemePalette(
  background: _superDarkBg,
  surface: _superDarkSurface,
  surfaceRaised: _superDarkSurfaceRaised,
  card: _superDarkCard,
  textPrimary: _superDarkTextPrimary,
  textSecondary: _superDarkTextSecondary,
  divider: _superDarkDivider,
);

class _ThemePalette {
  const _ThemePalette({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.card,
    required this.textPrimary,
    required this.textSecondary,
    required this.divider,
  });

  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color card;
  final Color textPrimary;
  final Color textSecondary;
  final Color divider;
}

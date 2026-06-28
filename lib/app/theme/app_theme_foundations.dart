part of 'app_theme.dart';

const _surfaceColor = AppTokens.bg;
const _surfaceColorRaised = AppTokens.raised;
const _cardColor = AppTokens.surface;
const _textPrimary = AppTokens.inkPrimary;
const _textSecondary = AppTokens.inkSecondary;
const _dividerColor = AppTokens.lightBorder;

const _darkBg = AppTokens.bgDark;
const _darkSurface = AppTokens.surfaceDark;
const _darkSurfaceRaised = AppTokens.raisedDark;
const _darkCard = AppTokens.surfaceDark;
const _darkTextPrimary = AppTokens.inkPrimaryDk;
const _darkTextSecondary = AppTokens.inkSecDk;
const _darkDivider = AppTokens.border;

const _superDarkBg = Color(0xFF080807);
const _superDarkSurface = AppTokens.bgDark;
const _superDarkSurfaceRaised = AppTokens.surfaceDark;
const _superDarkCard = AppTokens.raisedDark;
const _superDarkTextPrimary = AppTokens.inkPrimaryDk;
const _superDarkTextSecondary = AppTokens.inkSecDk;
const _superDarkDivider = AppTokens.border;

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

part of 'app_theme.dart';

const _surfaceColor = ZapTokens.bg;
const _surfaceColorRaised = ZapTokens.raised;
const _cardColor = ZapTokens.surface;
const _textPrimary = ZapTokens.inkPrimary;
const _textSecondary = ZapTokens.inkSecondary;
const _dividerColor = ZapTokens.lightBorder;

const _darkBg = ZapTokens.bgDark;
const _darkSurface = ZapTokens.surfaceDark;
const _darkSurfaceRaised = ZapTokens.raisedDark;
const _darkCard = ZapTokens.surfaceDark;
const _darkTextPrimary = ZapTokens.inkPrimaryDk;
const _darkTextSecondary = ZapTokens.inkSecDk;
const _darkDivider = ZapTokens.border;

const _superDarkBg = Color(0xFF080807);
const _superDarkSurface = ZapTokens.bgDark;
const _superDarkSurfaceRaised = ZapTokens.surfaceDark;
const _superDarkCard = ZapTokens.raisedDark;
const _superDarkTextPrimary = ZapTokens.inkPrimaryDk;
const _superDarkTextSecondary = ZapTokens.inkSecDk;
const _superDarkDivider = ZapTokens.border;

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

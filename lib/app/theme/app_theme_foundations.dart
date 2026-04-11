part of 'app_theme.dart';

const _surfaceColor = Color(0xFFF6F4EF);
const _surfaceColorRaised = Color(0xFFFCFBF8);
const _cardColor = Color(0xFFFFFFFF);
const _textPrimary = Color(0xFF111318);
const _textSecondary = Color(0xFF5E6573);
const _dividerColor = Color(0xFFD8D2C5);

const _darkBg = Color(0xFF0A0B0D);
const _darkSurface = Color(0xFF111317);
const _darkSurfaceRaised = Color(0xFF171A1F);
const _darkCard = Color(0xFF15181D);
const _darkTextPrimary = Color(0xFFF5F6F7);
const _darkTextSecondary = Color(0xFFA1A7B3);
const _darkDivider = Color(0xFF2A2E36);

const _superDarkBg = Color(0xFF050607);
const _superDarkSurface = Color(0xFF0C0E11);
const _superDarkSurfaceRaised = Color(0xFF121519);
const _superDarkCard = Color(0xFF101317);
const _superDarkTextPrimary = Color(0xFFF7F8F8);
const _superDarkTextSecondary = Color(0xFFA5ABB6);
const _superDarkDivider = Color(0xFF20242B);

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

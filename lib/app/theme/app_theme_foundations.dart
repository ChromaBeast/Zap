part of 'app_theme.dart';

const _surfaceColor = Color(0xFFF4F7FC);
const _surfaceColorRaised = Color(0xFFFBFCFF);
const _cardColor = Colors.white;
const _textPrimary = Color(0xFF121826);
const _textSecondary = Color(0xFF667085);
const _dividerColor = Color(0xFFD9E2F1);

const _darkBg = Color(0xFF0F1117);
const _darkSurface = Color(0xFF161B2A);
const _darkSurfaceRaised = Color(0xFF20283B);
const _darkCard = Color(0xFF1B2233);
const _darkTextPrimary = Color(0xFFF0F2FF);
const _darkTextSecondary = Color(0xFF8892B0);
const _darkDivider = Color(0xFF30384E);

const _superDarkBg = Color(0xFF000000);
const _superDarkSurface = Color(0xFF05070D);
const _superDarkSurfaceRaised = Color(0xFF0B1020);
const _superDarkCard = Color(0xFF101728);
const _superDarkTextPrimary = Color(0xFFF4F7FF);
const _superDarkTextSecondary = Color(0xFF9AA6C6);
const _superDarkDivider = Color(0xFF202A40);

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

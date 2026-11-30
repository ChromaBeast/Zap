import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';

enum AmbientMode { none, breathe, pulse, particles }

/// Material 3 Expressive design tokens for Zap, Neutral colour scheme.
///
/// Mirrors the `zap` Figma file: colours come from
/// `ColorScheme.fromSeed(seedColor: seed, dynamicSchemeVariant: neutral)` and
/// signal hues are harmonized to the same seed. Context helpers return the
/// active [ColorScheme] roles so light, dark and super-dark stay in step.
class AppTokens {
  const AppTokens._();

  /// Seed for the Neutral scheme (Zap's original signal blue).
  static const Color seed = Color(0xFF3D8EFF);

  // Neutral surfaces (M3 surface / surface-container / -high).
  static const Color bg = Color(0xFFFCF8FA);
  static const Color bgDark = Color(0xFF131315);
  static const Color surface = Color(0xFFF0EDEE);
  static const Color surfaceDark = Color(0xFF1F1F21);
  static const Color raised = Color(0xFFEAE7E9);
  static const Color raisedDark = Color(0xFF2A2A2B);

  // Signal colours: tone 60 of each seed-harmonized palette, which keeps 3:1
  // UI contrast on both light and dark surfaces. Use the *For helpers or the
  // *Strong shades for text.
  static const Color signalBlue = Color(0xFF8B919F);
  static const Color signalAmber = Color(0xFFDA7638);
  static const Color signalGreen = Color(0xFF00A56E);
  static const Color signalRose = Color(0xFFFF5449);
  static const Color signalPurple = Color(0xFFA875FF);

  // Containers and text-safe (tone 40) shades for light surfaces.
  static const Color successStrong = Color(0xFF006C47);
  static const Color successTint = Color(0xFF59FEB5);
  static const Color tealSignal = Color(0xFF00A1A7);
  static const Color dangerStrong = Color(0xFFBA1A1A);
  static const Color warningStrong = Color(0xFF9A4605);
  static const Color nearbyStrong = Color(0xFF00696D);
  static const Color friendStrong = Color(0xFF7539D0);

  // Text: M3 on-surface / on-surface-variant (AA on every surface container).
  static const Color inkPrimary = Color(0xFF1B1B1D);
  static const Color inkSecondary = Color(0xFF474648);
  static const Color inkTertiary = Color(0xFF474648);
  static const Color inkPrimaryDk = Color(0xFFE4E2E3);
  static const Color inkSecDk = Color(0xFFC8C6C7);
  static const Color inkTerDk = Color(0xFFC8C6C7);

  // Compatibility aliases used by the older app layer.
  static const Color primary = signalBlue;

  /// Light-scheme primary: white text on it is 6.4:1.
  static const Color primaryDark = Color(0xFF595E6C);

  /// Dark-scheme on-primary, for text on a dark-scheme primary fill.
  static const Color onSignalBlue = Color(0xFF2B303C);
  static const Color success = signalGreen;
  static const Color warning = signalAmber;
  static const Color error = signalRose;
  static const Color info = signalBlue;
  static const Color border = Color(0xFF929092);
  static const Color lightSurface = bg;
  static const Color lightSurfaceCard = surface;
  static const Color lightSurfaceElevated = raised;
  static const Color lightOnSurface = inkPrimary;
  static const Color lightOnSurfaceMuted = inkSecondary;
  static const Color lightBorder = Color(0xFF787778);
  static const Color surfaceCard = surfaceDark;
  static const Color surfaceElevated = raisedDark;
  static const Color onSurface = inkPrimaryDk;
  static const Color onSurfaceMuted = inkSecDk;

  static const String fontFamily = 'GoogleSans';

  /// Fallback chain so text renders with a close geometric sans-serif if the
  /// bundled GoogleSans asset is still loading or unavailable on a platform.
  static const List<String> fontFamilyFallback = [
    'SF Pro Display',
    'Segoe UI',
    'Roboto',
    'Inter',
    'system-ui',
  ];

  // M3 Expressive type roles (Figma text style in brackets).
  // Display Small, emphasized [Display/Hero].
  static const TextStyle hero = TextStyle(
    fontFamily: fontFamily,
    fontSize: 36,
    fontWeight: FontWeight.w500,
    height: 44 / 36,
    letterSpacing: 0,
  );
  // Headline Medium, emphasized [Display/Large].
  static const TextStyle displayLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w500,
    height: 36 / 28,
    letterSpacing: 0,
  );
  // Title Large, emphasized [Display/Medium].
  static const TextStyle displayMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w500,
    height: 28 / 22,
    letterSpacing: 0,
  );
  // Title Medium, emphasized [Title/Large].
  static const TextStyle titleLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 24 / 16,
    letterSpacing: 0.15,
  );
  // Title Medium [Title/Medium].
  static const TextStyle titleMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 24 / 16,
    letterSpacing: 0.15,
  );
  // Body Large [Body/Default].
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
    letterSpacing: 0.5,
  );
  // Body Medium [Body/Small].
  static const TextStyle bodyMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    letterSpacing: 0.25,
  );
  static const TextStyle bodyLg = body;
  // Label Small raised to the 12px accessibility floor [Label/Caps].
  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    letterSpacing: 0.5,
  );

  static const double space2 = 2;
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double space40 = 40;
  static const double space48 = 48;
  static const double space64 = 64;

  static const double xs = space4;
  static const double sm = space8;
  static const double md = space16;
  static const double lg = space24;
  static const double xl = space32;
  static const double xxl = space48;

  static const double r8 = 8;
  static const double r10 = 10;
  static const double r12 = 12;
  static const double r14 = 14;
  static const double r16 = 16;
  static const double r18 = 18;
  static const double r20 = 20;
  static const double r24 = 24;
  static const double r28 = 28;
  static const double r32 = 32;
  static const double rFull = 999;

  // M3 Expressive corner roles: small 8, medium 12, large 16,
  // large-increased 20, extra-large 28, extra-large-increased 32, full.
  static const double radiusSm = r8;
  static const double radiusMd = r12;
  static const double radiusLg = r16;
  static const double radiusXl = r28;
  static const double radiusFull = rFull;

  // Motion lives in [AppMotion] (core/theme/app_motion.dart); these aliases
  // exist so existing call sites keep compiling. Do not add new values here.
  static const Duration instant = AppMotion.instant;
  static const Duration quick = AppMotion.quick;
  static const Duration normal = AppMotion.normal;
  static const Duration slow = AppMotion.slow;
  static const Duration glacial = AppMotion.glacial;

  static const Curve spring = AppMotion.spring;
  static const Curve ease = AppMotion.ease;
  static const Curve decel = AppMotion.decel;
  static const Curve accel = AppMotion.accel;

  // Letter-spacing. Tight for display sizes, M3 label tracking for tags, and
  // generous tracking only for monospace connection codes.
  static const double trackingTight = -0.3;
  static const double trackingCaps = 0.5;
  static const double trackingCode = 4;

  /// Tabular figures for live-updating numeric data (transfer speeds, sizes,
  /// percentages) so digits keep a fixed advance width and don't jitter.
  static const List<FontFeature> tabularNums = [FontFeature.tabularFigures()];

  /// M3 Expressive uses tonal surfaces and elevation instead of coloured
  /// glows; kept for existing call sites and returns elevation level 1.
  static List<BoxShadow> glow(Color color, double radius) => shadowSm;

  /// M3 elevation level 1.
  static List<BoxShadow> get shadowSm => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.30),
          blurRadius: 2,
          offset: const Offset(0, 1),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.15),
          blurRadius: 3,
          spreadRadius: 1,
          offset: const Offset(0, 1),
        ),
      ];

  /// M3 elevation level 3.
  static List<BoxShadow> get shadowMd => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.30),
          blurRadius: 3,
          offset: const Offset(0, 1),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.15),
          blurRadius: 8,
          spreadRadius: 3,
          offset: const Offset(0, 4),
        ),
      ];

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static ColorScheme _scheme(BuildContext context) =>
      Theme.of(context).colorScheme;

  static Color backgroundFor(BuildContext context) => _scheme(context).surface;

  static Color cardFor(BuildContext context) =>
      _scheme(context).surfaceContainer;

  static Color elevatedFor(BuildContext context) =>
      _scheme(context).surfaceContainerHigh;

  static Color textFor(BuildContext context) => _scheme(context).onSurface;

  static Color mutedTextFor(BuildContext context) =>
      _scheme(context).onSurfaceVariant;

  static Color tertiaryTextFor(BuildContext context) =>
      _scheme(context).onSurfaceVariant;

  /// Primary role: text-safe on every surface in both brightnesses.
  static Color accentFor(BuildContext context) => _scheme(context).primary;

  /// Surfaces for sheets, dialogs and popovers.
  static Color elevatedSurfaceFor(BuildContext context) =>
      _scheme(context).surfaceContainerLow;

  /// Hairline dividers and quiet card outlines.
  static Color subtleBorderFor(BuildContext context) =>
      _scheme(context).outlineVariant;

  static Color successFor(BuildContext context) =>
      isDark(context) ? const Color(0xFF30E19B) : successStrong;

  static Color dangerFor(BuildContext context) => _scheme(context).error;

  static Color borderFor(BuildContext context) => _scheme(context).outline;

  static TextStyle withTextColor(BuildContext context, TextStyle style) =>
      style.copyWith(color: textFor(context));

  static TextStyle withMutedColor(BuildContext context, TextStyle style) =>
      style.copyWith(color: mutedTextFor(context));
}

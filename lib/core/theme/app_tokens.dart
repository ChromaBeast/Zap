import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';

enum AmbientMode { none, breathe, pulse, particles }

/// Neural Expressive design tokens for Zap.
///
/// Keep color, spacing, radius, motion, and text decisions centralized here so
/// widgets can render correctly in light and dark mode without screen-level
/// conditionals.
class AppTokens {
  const AppTokens._();

  // Warm neutrals.
  static const Color bg = Color(0xFFFAF9F7);
  static const Color bgDark = Color(0xFF111110);
  static const Color surface = Color(0xFFF2F0EC);
  static const Color surfaceDark = Color(0xFF1C1B19);
  static const Color raised = Color(0xFFECE9E3);
  static const Color raisedDark = Color(0xFF242320);

  // Signal colors. These should appear as light, glow, and state accents.
  static const Color signalBlue = Color(0xFF3D8EFF);
  static const Color signalAmber = Color(0xFFFF9500);
  static const Color signalGreen = Color(0xFF30D158);
  static const Color signalRose = Color(0xFFFF453A);
  static const Color signalPurple = Color(0xFFBF5AF2);

  // Derived state tints. Strong green for small badge text/icons where
  // signalGreen lacks contrast on light surfaces; tint for badge fills.
  static const Color successStrong = Color(0xFF166534);
  static const Color successTint = Color(0xFFDCFCE7);
  static const Color tealSignal = Color(0xFF00B8A9);

  // Text-safe (WCAG AA) signal shades for light surfaces.
  static const Color dangerStrong = Color(0xFFB42318);
  static const Color warningStrong = Color(0xFFB45309);
  static const Color nearbyStrong = Color(0xFF00796F);
  static const Color friendStrong = Color(0xFF8E3BBE);

  // Text. Every level meets WCAG AA (4.5:1) on bg, surface and raised.
  static const Color inkPrimary = Color(0xFF1A1916);
  static const Color inkSecondary = Color(0xFF59564F);
  static const Color inkTertiary = Color(0xFF6B6860);
  static const Color inkPrimaryDk = Color(0xFFF5F3EF);
  static const Color inkSecDk = Color(0xFF9E9B95);
  static const Color inkTerDk = Color(0xFF8C8981);

  // Compatibility aliases used by the older app layer.
  static const Color primary = signalBlue;

  /// Deep blue: white text on it is 6:1; as text on light surfaces ≥4.9:1.
  static const Color primaryDark = Color(0xFF1F5FC4);

  /// Text/icons placed on a [signalBlue] fill in dark mode (5.4:1).
  static const Color onSignalBlue = Color(0xFF0A1A33);
  static const Color success = signalGreen;
  static const Color warning = signalAmber;
  static const Color error = signalRose;
  static const Color info = signalBlue;
  static const Color border = Color(0xFF34322D);
  static const Color lightSurface = bg;
  static const Color lightSurfaceCard = surface;
  static const Color lightSurfaceElevated = raised;
  static const Color lightOnSurface = inkPrimary;
  static const Color lightOnSurfaceMuted = inkSecondary;
  static const Color lightBorder = Color(0xFFD8D2C5);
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

  static const TextStyle hero = TextStyle(
    fontFamily: fontFamily,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    height: 1,
    letterSpacing: 0,
  );
  static const TextStyle displayLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.1,
    letterSpacing: 0,
  );
  static const TextStyle displayMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0,
  );
  static const TextStyle titleLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: 0,
  );
  static const TextStyle titleMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.4,
    letterSpacing: 0,
  );
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.6,
    letterSpacing: 0,
  );
  static const TextStyle bodyMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0,
  );
  static const TextStyle bodyLg = body;
  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1,
    letterSpacing: 0,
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

  static const double radiusSm = r8;
  static const double radiusMd = r12;
  static const double radiusLg = r16;
  static const double radiusXl = r24;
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

  // Letter-spacing. Tight for display sizes, wide for tag/label caps, and
  // generous tracking only for monospace connection codes.
  static const double trackingTight = -0.3;
  static const double trackingCaps = 0.8;
  static const double trackingCode = 4;

  /// Tabular figures for live-updating numeric data (transfer speeds, sizes,
  /// percentages) so digits keep a fixed advance width and don't jitter.
  static const List<FontFeature> tabularNums = [FontFeature.tabularFigures()];

  static List<BoxShadow> glow(Color color, double radius) => [
        BoxShadow(
          color: color.withValues(alpha: 0.22),
          blurRadius: radius,
        ),
      ];

  static BoxDecoration glowBlue(double radius) => BoxDecoration(
        boxShadow: glow(signalBlue, radius),
      );

  static BoxDecoration glowAmber(double radius) => BoxDecoration(
        boxShadow: glow(signalAmber, radius),
      );

  static BoxDecoration glowGreen(double radius) => BoxDecoration(
        boxShadow: glow(signalGreen, radius),
      );

  static BoxDecoration glowRose(double radius) => BoxDecoration(
        boxShadow: glow(signalRose, radius),
      );

  static BoxDecoration glowPurple(double radius) => BoxDecoration(
        boxShadow: glow(signalPurple, radius),
      );

  static List<BoxShadow> get shadowSm => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.10),
          blurRadius: 12,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> get shadowMd => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.14),
          blurRadius: 24,
          offset: const Offset(0, 12),
        ),
      ];

  static List<BoxShadow> get glowPrimary => glow(signalBlue, 24);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color backgroundFor(BuildContext context) =>
      isDark(context) ? bgDark : bg;

  static Color cardFor(BuildContext context) =>
      isDark(context) ? surfaceDark : surface;

  static Color elevatedFor(BuildContext context) =>
      isDark(context) ? raisedDark : raised;

  static Color textFor(BuildContext context) =>
      isDark(context) ? inkPrimaryDk : inkPrimary;

  static Color mutedTextFor(BuildContext context) =>
      isDark(context) ? inkSecDk : inkSecondary;

  static Color tertiaryTextFor(BuildContext context) =>
      isDark(context) ? inkTerDk : inkTertiary;

  /// Blue for text and small icons: [primaryDark] on light, [signalBlue] on
  /// dark. Raw [signalBlue] is only ~3:1 on light surfaces.
  static Color accentFor(BuildContext context) =>
      isDark(context) ? signalBlue : primaryDark;

  /// Surfaces for sheets, dialogs and popovers.
  static Color elevatedSurfaceFor(BuildContext context) =>
      isDark(context) ? raisedDark : Colors.white;

  /// Hairline dividers and quiet card outlines.
  static Color subtleBorderFor(BuildContext context) =>
      isDark(context) ? const Color(0xFF2C2B27) : const Color(0xFFE4E0D7);

  static Color successFor(BuildContext context) =>
      isDark(context) ? signalGreen : successStrong;

  static Color dangerFor(BuildContext context) =>
      isDark(context) ? signalRose : dangerStrong;

  static Color borderFor(BuildContext context) =>
      isDark(context) ? border : lightBorder;

  static TextStyle withTextColor(BuildContext context, TextStyle style) =>
      style.copyWith(color: textFor(context));

  static TextStyle withMutedColor(BuildContext context, TextStyle style) =>
      style.copyWith(color: mutedTextFor(context));
}

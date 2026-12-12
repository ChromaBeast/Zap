import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_color_schemes.dart';
import 'package:zap/core/theme/app_motion.dart';

export 'package:zap/core/theme/app_color_schemes.dart';

enum AmbientMode { none, breathe, pulse, particles }

/// Material 3 Expressive design tokens for Zap: Neutral surfaces with the
/// golden-ratio brand palette ([AppGoldenPalette]).
///
/// Colour roles (surfaces, ink, outline, primary) are not stored here: they
/// come from [AppColorSchemes], read through `Theme.of(context).colorScheme`
/// or the context helpers below, so light, dark and super-dark stay in step.
/// This class owns only what the scheme has no role for: the signal hues
/// (harmonized to the same seed), their light-mode tints, type, spacing,
/// radii and elevation.
class AppTokens {
  const AppTokens._();

  // Signal colours keep 3:1 UI contrast on both light and dark surfaces. Use
  // [signalToneFor] or the *Strong shades for text. The blue signal is the
  // golden palette's Main (3.1:1 on the light surface, 5.8:1 on the dark
  // one); the others are tone 60 of each seed-harmonized palette.
  static const Color signalBlue = AppGoldenPalette.main;
  static const Color signalAmber = Color(0xFFDA7638);
  static const Color signalGreen = Color(0xFF00A56E);
  static const Color signalRose = Color(0xFFFF5449);
  static const Color signalPurple = Color(0xFFA875FF);
  static const Color tealSignal = Color(0xFF00A1A7);

  // Text-safe (tone 40) shades of the signals for light surfaces.
  static const Color successStrong = Color(0xFF006C47);
  static const Color warningStrong = Color(0xFF9A4605);
  static const Color nearbyStrong = Color(0xFF00696D);
  static const Color friendStrong = Color(0xFF7539D0);

  // Soft light-mode tints of the signals; dark mode tints the signal itself.
  static const Color successTint = Color(0xFF59FEB5);

  /// Pale green for pills and tiles on light surfaces ([successTint] is a
  /// vivid highlight meant for icons on dark surfaces such as toasts).
  static const Color successSoft = Color(0xFFDDF3E7);
  static const Color tintBlue = Color(0xFFE8F1FF);
  static const Color tintTeal = Color(0xFFDDF7F4);
  static const Color tintPurple = Color(0xFFF5E8FD);
  static const Color tintDanger = Color(0xFFFDE8E7);
  static const Color tintAmber = Color(0xFFFFF1DC);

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

  /// Brand fill that carries white text in every theme: the light scheme's
  /// primary, the golden palette's Main deep (7.1:1 with white).
  static Color get brandFill => AppColorSchemes.light.primary;

  /// Brand colour for selected controls (switches, checkboxes): the signal
  /// blue on dark surfaces, [brandFill] on light ones.
  static Color brandFor(BuildContext context) =>
      isDark(context) ? signalBlue : brandFill;

  /// Progress bars and indicators: >=3:1 non-text contrast on light and dark
  /// surfaces ([signalBlue] grey is only ~2.9:1 on light surfaces).
  static Color progressFor(BuildContext context) => brandFor(context);

  /// AA-safe foreground for a signal [color] on the current brightness: the
  /// bright signal on dark surfaces, its tone-40 shade on light ones.
  static Color signalToneFor(BuildContext context, Color color) {
    if (isDark(context)) return color;
    if (color == signalPurple) return friendStrong;
    if (color == signalAmber) return warningStrong;
    if (color == signalGreen) return successStrong;
    if (color == tealSignal) return nearbyStrong;
    return brandFill;
  }

  /// Soft friend tint behind avatars and friend glyphs.
  static Color friendTintFor(BuildContext context) =>
      isDark(context) ? signalPurple.withValues(alpha: 0.18) : tintPurple;

  static TextStyle withTextColor(BuildContext context, TextStyle style) =>
      style.copyWith(color: textFor(context));

  static TextStyle withMutedColor(BuildContext context, TextStyle style) =>
      style.copyWith(color: mutedTextFor(context));
}

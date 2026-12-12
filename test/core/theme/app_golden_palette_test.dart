import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/core/theme/app_color_schemes.dart';

typedef _P = AppGoldenPalette;

/// Channels may differ by one step from HSB rounding.
Matcher _closeTo(Color expected) => predicate<Color>((actual) {
      int channel(Color c, int shift) => (c.toARGB32() >> shift) & 0xFF;
      return [0, 8, 16].every((shift) {
        final diff = channel(actual, shift) - channel(expected, shift);
        return diff.abs() <= 1;
      });
    }, 'within one step of $expected');

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  final main = HSVColor.fromColor(_P.main);

  Color hsb(double hue, double saturation, double brightness) =>
      HSVColor.fromAHSV(1, hue % 360, saturation, brightness).toColor();

  group('golden ratio rule', () {
    test('Accent is Main minus the golden angle at 95% brightness', () {
      expect(
        _P.accent,
        _closeTo(hsb(main.hue - _P.goldenAngle, main.saturation, 0.95)),
      );
    });

    test('Light is Main with saturation × 0.382 at 81% brightness', () {
      expect(
        _P.light,
        _closeTo(hsb(main.hue, main.saturation * _P.minor, 0.81)),
      );
    });

    test('Dark is Main with brightness × 0.382', () {
      expect(
        _P.dark,
        _closeTo(hsb(main.hue, main.saturation, main.value * _P.minor)),
      );
    });

    test('AA helpers step brightness by the same golden ratios', () {
      final dark = HSVColor.fromColor(_P.dark);
      final accent = HSVColor.fromColor(_P.accent);
      expect(
        _P.ink,
        _closeTo(hsb(dark.hue, dark.saturation, dark.value * _P.major)),
      );
      expect(
        _P.mainDeep,
        _closeTo(hsb(main.hue, main.saturation, main.value * _P.major)),
      );
      expect(
        _P.accentDeep,
        _closeTo(hsb(accent.hue, accent.saturation, accent.value * _P.minor)),
      );
    });
  });

  group('WCAG AA text contrast (4.5:1)', () {
    void expectAA(Color fg, Color bg, String pair) {
      expect(_contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: pair);
    }

    test('each brand role pairs with its on-colour', () {
      for (final scheme in [
        AppColorSchemes.light,
        AppColorSchemes.dark,
        AppColorSchemes.superDark,
      ]) {
        final name = scheme.brightness.name;
        expectAA(scheme.onPrimary, scheme.primary, '$name onPrimary');
        expectAA(scheme.onPrimaryContainer, scheme.primaryContainer,
            '$name onPrimaryContainer');
        expectAA(scheme.onSecondary, scheme.secondary, '$name onSecondary');
        expectAA(scheme.onSecondaryContainer, scheme.secondaryContainer,
            '$name onSecondaryContainer');
        expectAA(scheme.onTertiary, scheme.tertiary, '$name onTertiary');
        expectAA(scheme.onTertiaryContainer, scheme.tertiaryContainer,
            '$name onTertiaryContainer');
      }
    });

    test('primary on the base surfaces, secondary on every surface', () {
      for (final scheme in [
        AppColorSchemes.light,
        AppColorSchemes.dark,
        AppColorSchemes.superDark,
      ]) {
        final name = scheme.brightness.name;
        for (final surface in [
          scheme.surface,
          scheme.surfaceContainerLow,
          scheme.surfaceContainer,
        ]) {
          expectAA(scheme.primary, surface, '$name primary on $surface');
        }
        for (final surface in [
          scheme.surface,
          scheme.surfaceContainerLow,
          scheme.surfaceContainer,
          scheme.surfaceContainerHigh,
          scheme.surfaceContainerHighest,
        ]) {
          expectAA(scheme.secondary, surface, '$name secondary on $surface');
        }
      }
    });

    test('light primary stays text-safe on every light surface', () {
      final scheme = AppColorSchemes.light;
      expectAA(scheme.primary, scheme.surfaceContainerHigh, 'high');
      expectAA(scheme.primary, scheme.surfaceContainerHighest, 'highest');
    });
  });
}

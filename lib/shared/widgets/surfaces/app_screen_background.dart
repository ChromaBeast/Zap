import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zap/app/theme/app_theme.dart';

class AppScreenBackground extends StatelessWidget {
  final Widget child;

  const AppScreenBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isSuperDark = AppTheme.isSuperDarkTheme(theme);
    final topTone = isSuperDark
        ? const Color(0xFF02040A)
        : isDark
            ? const Color(0xFF07101D)
            : const Color(0xFFF5FBFF);
    final bottomTone = theme.scaffoldBackgroundColor;
    final ringColor = AppTheme.primaryColor.withValues(
      alpha: isDark ? 0.22 : 0.18,
    );
    final beamStart = AppTheme.secondaryColor.withValues(
      alpha: isDark ? 0.18 : 0.14,
    );
    final beamEnd = AppTheme.accentTeal.withValues(
      alpha: isDark ? 0.12 : 0.1,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topTone, bottomTone],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -110,
            right: -84,
            child: _SignalRing(
              size: 320,
              color: ringColor,
            ),
          ),
          Positioned(
            bottom: -170,
            left: -90,
            child: _SignalRing(
              size: 280,
              color: AppTheme.secondaryColor.withValues(
                alpha: isDark ? 0.18 : 0.14,
              ),
            ),
          ),
          Positioned(
            top: 128,
            left: -56,
            child: _EnergyBeam(
              width: 210,
              height: 210,
              angle: -0.78,
              colors: [beamStart, beamEnd],
            ),
          ),
          Positioned(
            bottom: 72,
            right: -42,
            child: _EnergyBeam(
              width: 180,
              height: 180,
              angle: 0.36,
              colors: [beamEnd, Colors.transparent],
            ),
          ),
          Positioned(
            top: -52,
            left: 42,
            child: _AccentOrb(
              size: 172,
              color: AppTheme.primaryColor.withValues(alpha: isDark ? 0.08 : 0.1),
            ),
          ),
          Positioned(
            bottom: 112,
            right: 80,
            child: _AccentOrb(
              size: 144,
              color: AppTheme.accentTeal.withValues(
                alpha: isDark ? 0.07 : 0.08,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _SignalRing extends StatelessWidget {
  const _SignalRing({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: color,
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: color.a * 0.75),
              blurRadius: 34,
              spreadRadius: 6,
            ),
          ],
        ),
      ),
    );
  }
}

class _EnergyBeam extends StatelessWidget {
  const _EnergyBeam({
    required this.width,
    required this.height,
    required this.angle,
    required this.colors,
  });

  final double width;
  final double height;
  final double angle;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Transform.rotate(
        angle: angle,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(height),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                colors.first,
                if (colors.length > 1) colors.last else Colors.transparent,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: colors.first.withValues(alpha: colors.first.a * 0.4),
                blurRadius: 42,
                spreadRadius: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccentOrb extends StatelessWidget {
  const _AccentOrb({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Transform.rotate(
        angle: math.pi / 8,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                color,
                color.withValues(alpha: color.a * 0.35),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

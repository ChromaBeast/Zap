import 'package:flutter/material.dart';
import 'package:unishare_app/app/theme/app_theme.dart';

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
        ? Colors.black
        : isDark
            ? const Color(0xFF131929)
            : const Color(0xFFF8FBFF);
    final bottomTone = Theme.of(context).scaffoldBackgroundColor;
    final topOrbColor = isSuperDark
        ? AppTheme.primaryColor.withValues(alpha: 0.05)
        : isDark
            ? AppTheme.primaryColor.withValues(alpha: 0.08)
            : const Color(0x22135BEC);
    final sideOrbColor = isSuperDark
        ? AppTheme.accentTeal.withValues(alpha: 0.035)
        : isDark
            ? AppTheme.accentTeal.withValues(alpha: 0.06)
            : AppTheme.accentTeal.withValues(alpha: 0.08);
    final bottomOrbColor = isSuperDark
        ? AppTheme.primaryColor.withValues(alpha: 0.03)
        : isDark
            ? AppTheme.primaryColor.withValues(alpha: 0.05)
            : AppTheme.primaryColor.withValues(alpha: 0.06);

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
            top: -64,
            right: -52,
            child: _AccentOrb(
              size: 188,
              color: topOrbColor,
            ),
          ),
          Positioned(
            top: 160,
            left: -64,
            child: _AccentOrb(
              size: 164,
              color: sideOrbColor,
            ),
          ),
          Positioned(
            bottom: -88,
            right: -32,
            child: _AccentOrb(
              size: 176,
              color: bottomOrbColor,
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _AccentOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _AccentOrb({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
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
    );
  }
}

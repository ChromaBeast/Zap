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
    final baseTone = Color.alphaBlend(
      AppTheme.primaryColor.withValues(alpha: isDark ? 0.08 : 0.04),
      theme.scaffoldBackgroundColor,
    );
    final topPanel = Color.alphaBlend(
      AppTheme.secondaryColor.withValues(alpha: isDark ? 0.14 : 0.08),
      isSuperDark
          ? const Color(0xFF0B0D10)
          : isDark
              ? const Color(0xFF121418)
              : const Color(0xFFF9F7F2),
    );
    final gridColor = theme.dividerColor.withValues(alpha: isDark ? 0.14 : 0.3);
    final accentGlow =
        AppTheme.primaryColor.withValues(alpha: isDark ? 0.16 : 0.12);
    final edgeGlow =
        AppTheme.secondaryColor.withValues(alpha: isDark ? 0.12 : 0.08);
    final panelGlow =
        AppTheme.primaryColor.withValues(alpha: isDark ? 0.1 : 0.06);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            topPanel,
            baseTone,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Container(
                height: 220,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      topPanel,
                      baseTone,
                    ],
                  ),
                  border: Border(
                    bottom: BorderSide(color: gridColor),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: panelGlow,
                      blurRadius: 42,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _GridPainter(
                  color: gridColor,
                  step: 48,
                ),
              ),
            ),
          ),
          Positioned(
            top: 88,
            left: -72,
            child: _SoftGlow(
              size: 220,
              color: accentGlow,
            ),
          ),
          Positioned(
            bottom: -64,
            right: -40,
            child: _SoftGlow(
              size: 180,
              color: edgeGlow,
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter({
    required this.color,
    required this.step,
  });

  final Color color;
  final double step;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;

    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.step != step;
}

class _SoftGlow extends StatelessWidget {
  const _SoftGlow({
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
          boxShadow: [
            BoxShadow(
              color: color,
              blurRadius: size * 0.45,
              spreadRadius: size * 0.08,
            ),
          ],
        ),
      ),
    );
  }
}

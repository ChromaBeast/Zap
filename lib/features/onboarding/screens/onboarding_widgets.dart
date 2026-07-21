import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'onboarding_painter.dart';

// ─── Cinematic page ──────────────────────────────────────────────────────────

class CinematicPage extends StatefulWidget {
  final OnboardingPageData data;
  final double pageOffset;

  const CinematicPage({
    super.key,
    required this.data,
    required this.pageOffset,
  });

  @override
  State<CinematicPage> createState() => _CinematicPageState();
}

class _CinematicPageState extends State<CinematicPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = AppTokens.textFor(context);
    final mutedTextColor = AppTokens.mutedTextFor(context);
    final isDark = AppTokens.isDark(context);

    // Tint title subtly toward the page accent — barely perceptible but owned
    final tintedTitleColor =
        Color.lerp(textColor, widget.data.accent, 0.10) ?? textColor;

    // Parallax: slide and fade based on scroll position
    final opacity = (1.0 - widget.pageOffset.abs() * 1.2).clamp(0.0, 1.0);
    final slideX = widget.pageOffset * 240.0;
    final slideY = widget.pageOffset.abs() * 16.0;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Stack(
          children: [
            // Illustration canvas
            Positioned.fill(
              child: CustomPaint(
                painter: OnboardingPainter(
                  progress: _controller.value,
                  data: widget.data,
                  textColor: textColor,
                  mutedTextColor: mutedTextColor,
                  isDark: isDark,
                ),
              ),
            ),

            // Text content — parallax translated
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  28,
                  AppTokens.space64,
                  28,
                  160,
                ),
                child: Transform.translate(
                  offset: Offset(slideX, slideY),
                  child: Opacity(
                    opacity: opacity,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Page tag (accent label)
                        _AccentTag(
                          label:
                              'Step ${widget.data.stepNumber} of 4'.toUpperCase(),
                          color: widget.data.accent,
                        ),
                        const SizedBox(height: AppTokens.space12),

                        // Big cinematic title
                        Text(
                          widget.data.title,
                          style: const TextStyle(
                            fontFamily: AppTokens.fontFamily,
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                            height: 1.0,
                            letterSpacing: -2.0,
                          ).copyWith(color: tintedTitleColor),
                        ),
                        const SizedBox(height: AppTokens.space16),

                        // Glass pill behind description
                        _GlassDescriptionPill(
                          isDark: isDark,
                          child: Text(
                            widget.data.description,
                            style: AppTokens.bodyMd.copyWith(
                              color: mutedTextColor,
                              height: 1.55,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─── Accent tag ──────────────────────────────────────────────────────────────

class _AccentTag extends StatelessWidget {
  final String label;
  final Color color;

  const _AccentTag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 2,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
        const SizedBox(width: AppTokens.space8),
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTokens.fontFamily,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

// ─── Glass description pill ──────────────────────────────────────────────────

class _GlassDescriptionPill extends StatelessWidget {
  final Widget child;
  final bool isDark;

  const _GlassDescriptionPill({required this.child, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTokens.radiusLg),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space16,
            vertical: AppTokens.space12,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.black.withValues(alpha: 0.28)
                : Colors.white.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.white.withValues(alpha: 0.6),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ─── Page indicators ─────────────────────────────────────────────────────────

class OnboardingPageIndicators extends StatelessWidget {
  final int count;
  final double scrollOffset;

  const OnboardingPageIndicators({
    super.key,
    required this.count,
    required this.scrollOffset,
  });

  @override
  Widget build(BuildContext context) {
    const activeColor = AppTokens.signalBlue;
    final inactiveColor = AppTokens.signalBlue.withValues(alpha: 0.25);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final distance = (scrollOffset - index).abs();
        final double widthFactor = (1.0 - distance).clamp(0.0, 1.0);
        final double width = 8.0 + 24.0 * widthFactor;
        final Color color =
            Color.lerp(inactiveColor, activeColor, widthFactor) ??
                inactiveColor;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: width,
          height: 6,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppTokens.rFull),
            boxShadow: widthFactor > 0.5
                ? [
                    BoxShadow(
                      color: AppTokens.signalBlue.withValues(alpha: 0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }
}

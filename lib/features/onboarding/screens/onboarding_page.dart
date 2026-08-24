import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'onboarding_painter.dart';

/// One onboarding page: a full-bleed illustration with the step tag, title and
/// description parallaxing over it.
class CinematicPage extends StatefulWidget {
  const CinematicPage({
    super.key,
    required this.data,
    required this.stepLabel,
    required this.scroll,
    required this.index,
    required this.isActive,
  });

  final OnboardingPageData data;
  final String stepLabel;

  /// Live page-scroll position, shared by every page. Only the parallax
  /// transform listens, so a swipe rebuilds two widgets per page instead of the
  /// whole screen.
  final ValueListenable<double> scroll;

  /// This page's index, subtracted from [scroll] to get its own offset.
  final int index;

  /// Only the page in view drives its illustration loop.
  final bool isActive;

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
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncLoop();
  }

  @override
  void didUpdateWidget(covariant CinematicPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) _syncLoop();
  }

  void _syncLoop() {
    // All four pages used to run this loop at once, so three offscreen
    // full-screen painters repainted every frame. And an endless loop is the
    // first thing reduced motion should silence. Either way the illustration
    // holds where it is instead of vanishing.
    final shouldRun = widget.isActive && !AppMotion.isReduced(context);
    if (shouldRun) {
      if (!_controller.isAnimating) _controller.repeat();
    } else if (_controller.isAnimating) {
      _controller.stop();
    }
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
    final tintedTitleColor =
        Color.lerp(textColor, widget.data.accent, 0.10) ?? textColor;

    final width = MediaQuery.sizeOf(context).width;
    final reduced = AppMotion.isReduced(context);

    return Stack(
      children: [
        // Only the illustration rebuilds per frame now; the text below used to
        // be inside this builder and rebuilt with it.
        Positioned.fill(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                painter: OnboardingPainter(
                  progress: _controller.value,
                  data: widget.data,
                  textColor: textColor,
                  mutedTextColor: mutedTextColor,
                  isDark: isDark,
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.space24,
              AppTokens.space64,
              AppTokens.space24,
              160,
            ),
            child: ValueListenableBuilder<double>(
              valueListenable: widget.scroll,
              // Built once and handed through: the swipe only re-runs the
              // transform and opacity below.
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AccentTag(
                    label: widget.stepLabel,
                    color: widget.data.accent,
                  ),
                  const SizedBox(height: AppTokens.space12),
                  _Title(
                    text: widget.data.title,
                    color: tintedTitleColor,
                    viewportWidth: width,
                  ),
                  const SizedBox(height: AppTokens.space16),
                  AppGlassCard(
                    blur: 12,
                    opacity: isDark ? 0.55 : 0.72,
                    borderRadius: AppTokens.radiusLg,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.space16,
                      vertical: AppTokens.space12,
                    ),
                    child: Text(
                      widget.data.description,
                      style: AppTokens.body.copyWith(
                        color: mutedTextColor,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
              builder: (context, scroll, child) {
                final offset = scroll - widget.index;
                // Parallax as a fraction of the viewport. A flat 240px was two
                // thirds of a phone's width and a fifth of a maximised desktop
                // window, so the same swipe read as two different gestures.
                // Opacity bottoms out at 0.2 rather than 0: the old
                // `1 - |offset| * 1.2` hit zero at 0.83 and left a visibly blank
                // frame in the middle of every swipe.
                if (reduced) return child!;
                return Transform.translate(
                  offset: Offset(offset * width * 0.3, offset.abs() * 12),
                  child: Opacity(
                    opacity: (1.0 - offset.abs() * 0.8).clamp(0.2, 1.0),
                    child: child,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Page title. Tracking is tightened relative to the size rather than by a flat
/// -2.0, which was near -0.05em and pinched the letterforms.
class _Title extends StatelessWidget {
  const _Title({
    required this.text,
    required this.color,
    required this.viewportWidth,
  });

  final String text;
  final Color color;
  final double viewportWidth;

  @override
  Widget build(BuildContext context) {
    final size = viewportWidth < 380 ? 34.0 : AppTokens.hero.fontSize!;
    return Text(
      text,
      style: AppTokens.hero.copyWith(
        fontSize: size,
        letterSpacing: size * -0.02,
        color: color,
      ),
    );
  }
}

class _AccentTag extends StatelessWidget {
  const _AccentTag({required this.label, required this.color});

  final String label;
  final Color color;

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
          style: AppTokens.label.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
            letterSpacing: AppTokens.trackingCaps,
          ),
        ),
      ],
    );
  }
}

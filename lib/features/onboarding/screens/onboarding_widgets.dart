import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'onboarding_painter.dart';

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

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Stack(
          children: [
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
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.space24,
                  AppTokens.space64,
                  AppTokens.space24,
                  144,
                ),
                child: Transform.translate(
                  offset: Offset(widget.pageOffset * 220, 0),
                  child: Opacity(
                    opacity: (1.0 - widget.pageOffset.abs()).clamp(0.0, 1.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          widget.data.title,
                          style: AppTokens.displayLg.copyWith(
                            color: textColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: AppTokens.space12),
                        Text(
                          widget.data.description,
                          style: AppTokens.body.copyWith(
                            color: mutedTextColor,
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
    final activeColor = AppTokens.textFor(context);
    final inactiveColor = AppTokens.mutedTextFor(context).withValues(alpha: 0.35);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final distance = (scrollOffset - index).abs();
        final double widthFactor = (1.0 - distance).clamp(0.0, 1.0);
        final double width = 8.0 + 20.0 * widthFactor;
        final Color color = Color.lerp(inactiveColor, activeColor, widthFactor) ?? inactiveColor;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: AppTokens.space4),
          width: width,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppTokens.rFull),
          ),
        );
      }),
    );
  }
}

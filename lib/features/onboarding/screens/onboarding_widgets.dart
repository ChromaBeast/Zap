import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'onboarding_painter.dart';

class CinematicPage extends StatefulWidget {
  final OnboardingPageData data;

  const CinematicPage({super.key, required this.data});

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
          ],
        );
      },
    );
  }
}

class OnboardingPageIndicators extends StatelessWidget {
  final int count;
  final int activeIndex;

  const OnboardingPageIndicators({
    super.key,
    required this.count,
    required this.activeIndex,
  });

  @override
  Widget build(BuildContext context) {
    final activeIndicatorColor = AppTokens.textFor(context);
    final inactiveIndicatorColor = AppTokens.mutedTextFor(context).withValues(alpha: 0.3);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var index = 0; index < count; index++)
          AnimatedContainer(
            duration: AppMotion.normal,
            curve: AppMotion.spring,
            margin: const EdgeInsets.symmetric(horizontal: AppTokens.space4),
            width: index == activeIndex ? 28.0 : 8.0,
            height: 8,
            decoration: BoxDecoration(
              color: index == activeIndex ? activeIndicatorColor : inactiveIndicatorColor,
              borderRadius: BorderRadius.circular(AppTokens.rFull),
            ),
          ),
      ],
    );
  }
}

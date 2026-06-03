import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';
import 'package:zap/shared/state/app_runtime.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await Zap.find<OnboardingService>().markCompleted();
    if (!mounted) return;
    await Zap.offAllNamed(AppRoutes.root);
  }

  Future<void> _nextPage() async {
    await _pageController.nextPage(
      duration: ZapMotion.normal,
      curve: ZapMotion.ease,
    );
  }

  Future<void> _runSetupChecklist() async {
    await Zap.find<OnboardingService>().markCompleted();
    if (!mounted) return;
    await Zap.toNamed(AppRoutes.setupChecklist);
    if (!mounted) return;
    await Zap.offAllNamed(AppRoutes.root);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = [
      _OnboardingPageData(
        title: l10n?.onboardingSendTitle ?? 'Lightning Fast',
        description: l10n?.onboardingSendDescription ??
            'Pick files, choose a target, and send without public links.',
        color: ZapTokens.signalBlue,
        accent: ZapTokens.signalAmber,
        painter: _IllustrationKind.arcs,
      ),
      _OnboardingPageData(
        title: l10n?.onboardingPrivacyTitle ?? 'Works Everywhere',
        description: l10n?.onboardingPrivacyDescription ??
            'Discover devices, friends, and guests across local and remote paths.',
        color: ZapTokens.signalAmber,
        accent: ZapTokens.signalPurple,
        painter: _IllustrationKind.nodes,
      ),
      _OnboardingPageData(
        title: l10n?.onboardingTrackTitle ?? 'Your Files, Your Control',
        description: l10n?.onboardingTrackDescription ??
            'Keep permissions, progress, and privacy under your control.',
        color: ZapTokens.signalGreen,
        accent: ZapTokens.signalBlue,
        painter: _IllustrationKind.shield,
      ),
    ];
    final isLastPage = _pageIndex == pages.length - 1;

    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            physics: const BouncingScrollPhysics(),
            itemCount: pages.length,
            onPageChanged: (index) => setState(() => _pageIndex = index),
            itemBuilder: (context, index) => _CinematicPage(data: pages[index]),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      ZapTokens.bg.withValues(alpha: 0.10),
                      ZapTokens.bg.withValues(alpha: 0.94),
                    ],
                    stops: const [0, 0.58, 1],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(ZapTokens.space20),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: AnimatedOpacity(
                      opacity: isLastPage ? 0 : 1,
                      duration: ZapMotion.quick,
                      child: IgnorePointer(
                        ignoring: isLastPage,
                        child: ZapButton(
                          label: l10n?.onboardingSkip ?? 'Skip',
                          variant: ZapButtonVariant.ghost,
                          size: ZapButtonSize.sm,
                          onTap: _finish,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  _PageIndicators(count: pages.length, activeIndex: _pageIndex),
                  const SizedBox(height: ZapTokens.space20),
                  Row(
                    children: [
                      Expanded(
                        child: ZapButton(
                          label: isLastPage
                              ? (l10n?.onboardingFinish ?? 'Get Started')
                              : (l10n?.onboardingContinue ?? 'Continue'),
                          fullWidth: true,
                          onTap: isLastPage ? _finish : _nextPage,
                        ),
                      ),
                    ],
                  ),
                  if (isLastPage) ...[
                    const SizedBox(height: ZapTokens.space8),
                    ZapButton(
                      label: 'Run Setup Checklist',
                      variant: ZapButtonVariant.ghost,
                      size: ZapButtonSize.sm,
                      fullWidth: true,
                      onTap: _runSetupChecklist,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CinematicPage extends StatefulWidget {
  final _OnboardingPageData data;

  const _CinematicPage({required this.data});

  @override
  State<_CinematicPage> createState() => _CinematicPageState();
}

class _CinematicPageState extends State<_CinematicPage>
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _OnboardingPainter(
                  progress: _controller.value,
                  data: widget.data,
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  ZapTokens.space24,
                  ZapTokens.space64,
                  ZapTokens.space24,
                  132,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.data.title,
                      style: ZapTokens.hero.copyWith(
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.34),
                            blurRadius: 18,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: ZapTokens.space16),
                    Text(
                      widget.data.description,
                      style: ZapTokens.body.copyWith(
                        color: Colors.white.withValues(alpha: 0.84),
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

class _PageIndicators extends StatelessWidget {
  final int count;
  final int activeIndex;

  const _PageIndicators({required this.count, required this.activeIndex});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var index = 0; index < count; index++)
          AnimatedContainer(
            duration: ZapMotion.normal,
            curve: ZapMotion.spring,
            margin: const EdgeInsets.symmetric(horizontal: ZapTokens.space4),
            width: index == activeIndex ? 32 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: Colors.white
                  .withValues(alpha: index == activeIndex ? 1 : 0.4),
              borderRadius: BorderRadius.circular(ZapTokens.rFull),
            ),
          ),
      ],
    );
  }
}

class _OnboardingPainter extends CustomPainter {
  final double progress;
  final _OnboardingPageData data;

  const _OnboardingPainter({
    required this.progress,
    required this.data,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [data.color, data.accent],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    switch (data.painter) {
      case _IllustrationKind.arcs:
        _paintArcs(canvas, size);
        break;
      case _IllustrationKind.nodes:
        _paintNodes(canvas, size);
        break;
      case _IllustrationKind.shield:
        _paintShield(canvas, size);
        break;
    }
  }

  void _paintArcs(Canvas canvas, Size size) {
    final devicePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..style = PaintingStyle.fill;
    final left = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.12, size.height * 0.22, 78, 126),
      const Radius.circular(22),
    );
    final right = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.68, size.height * 0.30, 78, 126),
      const Radius.circular(22),
    );
    canvas.drawRRect(left, devicePaint);
    canvas.drawRRect(right, devicePaint);

    final arcPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.74)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 5; i++) {
      final phase = (progress + i / 5) % 1;
      final path = Path()
        ..moveTo(size.width * 0.26, size.height * (0.30 + i * 0.035))
        ..quadraticBezierTo(
          size.width * (0.43 + math.sin(phase * math.pi * 2) * 0.06),
          size.height * (0.14 + phase * 0.28),
          size.width * 0.72,
          size.height * (0.36 + i * 0.02),
        );
      canvas.drawPath(
          path,
          arcPaint
            ..color = Colors.white.withValues(alpha: 0.18 + phase * 0.58));
    }
  }

  void _paintNodes(Canvas canvas, Size size) {
    final nodes = List.generate(9, (index) {
      final angle = index * math.pi * 2 / 9 + progress * math.pi * 0.3;
      final radius = size.shortestSide * (0.18 + (index % 3) * 0.06);
      return Offset(
        size.width / 2 + math.cos(angle) * radius,
        size.height * 0.34 + math.sin(angle) * radius,
      );
    });
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..strokeWidth = 2;
    for (var i = 0; i < nodes.length; i++) {
      canvas.drawLine(nodes[i], nodes[(i + 2) % nodes.length], linePaint);
    }
    final nodePaint = Paint()..color = Colors.white.withValues(alpha: 0.72);
    for (final node in nodes) {
      canvas.drawCircle(node, 7, nodePaint);
    }
  }

  void _paintShield(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.34);
    final shield = Path()
      ..moveTo(center.dx, center.dy - 108)
      ..lineTo(center.dx + 92, center.dy - 58)
      ..quadraticBezierTo(
          center.dx + 76, center.dy + 86, center.dx, center.dy + 128)
      ..quadraticBezierTo(
          center.dx - 76, center.dy + 86, center.dx - 92, center.dy - 58)
      ..close();
    canvas.drawPath(
      shield,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.16)
        ..style = PaintingStyle.fill,
    );
    final glyphPaint = Paint()..color = Colors.white.withValues(alpha: 0.58);
    for (var i = 0; i < 12; i++) {
      final angle = progress * math.pi * 2 + i * math.pi * 2 / 12;
      final point = Offset(
        center.dx + math.cos(angle) * 116,
        center.dy + math.sin(angle) * 116,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: point, width: 24, height: 30),
          const Radius.circular(6),
        ),
        glyphPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OnboardingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.data != data;
}

class _OnboardingPageData {
  final String title;
  final String description;
  final Color color;
  final Color accent;
  final _IllustrationKind painter;

  const _OnboardingPageData({
    required this.title,
    required this.description,
    required this.color,
    required this.accent,
    required this.painter,
  });
}

enum _IllustrationKind { arcs, nodes, shield }

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/utils/support_actions.dart';

class AuthShell extends StatefulWidget {
  final String title;
  final String subtitle;
  final Widget form;
  final Widget? footer;
  final bool showLegalFooter;

  const AuthShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.form,
    this.footer,
    this.showLegalFooter = true,
  });

  @override
  State<AuthShell> createState() => _AuthShellState();
}

class _AuthShellState extends State<AuthShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: AppTokens.slow,
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final cardBgColor =
        AppTokens.cardFor(context).withValues(alpha: isDark ? 0.65 : 0.85);
    // Subtle uniform border — top edge gets a brand-cyan accent via BoxDecoration.
    final sideBorderColor =
        AppTokens.borderFor(context).withValues(alpha: 0.15);

    return AppScaffold(
      ambient: AmbientMode.breathe,
      padding: EdgeInsets.zero,
      safeArea: false,
      body: Container(
        alignment: Alignment.center,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space20,
            vertical: AppTokens.space40,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _ZapWordmark(),
                    const SizedBox(height: AppTokens.space32),
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppTokens.radiusXl),
                      child: BackdropFilter(
                        filter:
                            ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(
                            AppTokens.space24,
                            0,
                            AppTokens.space24,
                            AppTokens.space24,
                          ),
                          decoration: BoxDecoration(
                            color: cardBgColor,
                            borderRadius: BorderRadius.circular(
                                AppTokens.radiusXl),
                            border: Border(
                              top: BorderSide(
                                color: AppTokens.signalBlue
                                    .withValues(alpha: 0.55),
                                width: 2,
                              ),
                              left: BorderSide(
                                  color: sideBorderColor, width: 1),
                              right: BorderSide(
                                  color: sideBorderColor, width: 1),
                              bottom: BorderSide(
                                  color: sideBorderColor, width: 1),
                            ),
                            boxShadow: [
                              ...AppTokens.shadowMd,
                              BoxShadow(
                                color: AppTokens.signalBlue
                                    .withValues(alpha: 0.08),
                                blurRadius: 40,
                                offset: const Offset(0, -4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.stretch,
                            children: [
                              // Brand-cyan top cap indicator
                              Center(
                                child: Container(
                                  width: 40,
                                  height: 3,
                                  margin: const EdgeInsets.only(
                                      top: AppTokens.space16,
                                      bottom: AppTokens.space20),
                                  decoration: BoxDecoration(
                                    color: AppTokens.signalBlue
                                        .withValues(alpha: 0.45),
                                    borderRadius:
                                        BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                              Text(
                                widget.title,
                                textAlign: TextAlign.center,
                                style: AppTokens.displayMd.copyWith(
                                  color: AppTokens.textFor(context),
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: AppTokens.space8),
                              Text(
                                widget.subtitle,
                                textAlign: TextAlign.center,
                                style: AppTokens.bodyMd.copyWith(
                                  color:
                                      AppTokens.mutedTextFor(context),
                                ),
                              ),
                              const SizedBox(height: AppTokens.space24),
                              widget.form,
                              if (widget.footer != null) ...[
                                const SizedBox(
                                    height: AppTokens.space24),
                                Divider(
                                    color: sideBorderColor,
                                    thickness: 1),
                                const SizedBox(
                                    height: AppTokens.space16),
                                widget.footer!,
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (widget.showLegalFooter) ...[
                      const SizedBox(height: AppTokens.space24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'By continuing, you accept our ',
                            style: AppTokens.label.copyWith(
                              color: AppTokens.mutedTextFor(context),
                            ),
                          ),
                          GestureDetector(
                            onTap: SupportActions.openPrivacyPolicy,
                            child: Text(
                              'Privacy Policy',
                              style: AppTokens.label.copyWith(
                                color: AppTokens.signalBlue,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Wordmark ───────────────────────────────────────────────────────────────

class _ZapWordmark extends StatefulWidget {
  const _ZapWordmark();

  @override
  State<_ZapWordmark> createState() => _ZapWordmarkState();
}

class _ZapWordmarkState extends State<_ZapWordmark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ring;

  @override
  void initState() {
    super.initState();
    _ring = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _ring,
          builder: (context, child) {
            return CustomPaint(
              painter: _PulseRingPainter(
                progress: _ring.value,
                color: AppTokens.signalBlue,
              ),
              child: child,
            );
          },
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: AppTokens.glow(AppTokens.signalBlue, 48),
            ),
            child: Image.asset(
              'assets/icons/zap_logo_mark_transparent.png',
              width: 72,
              height: 72,
            ),
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        Text(
          'Zap',
          textAlign: TextAlign.center,
          style: AppTokens.displayMd.copyWith(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: AppTokens.textFor(context),
            letterSpacing: -1.2,
          ),
        ),
        const SizedBox(height: AppTokens.space4),
        Text(
          'Transfer at the speed of light',
          textAlign: TextAlign.center,
          style: AppTokens.label.copyWith(
            color: AppTokens.mutedTextFor(context),
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}

// ─── Pulsing ring painter ────────────────────────────────────────────────────

class _PulseRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _PulseRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.shortestSide / 2;

    // Two staggered rings for a breathing effect
    for (final offset in [0.0, 0.5]) {
      final t = ((progress + offset) % 1.0);
      final eased = Curves.easeOut.transform(t);
      final radius = baseRadius + eased * 28;
      final alpha = (1.0 - eased) * 0.35;

      if (alpha <= 0) continue;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = color.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PulseRingPainter old) =>
      old.progress != progress;
}

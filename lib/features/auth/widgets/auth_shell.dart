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
    final borderColor = AppTokens.borderFor(context).withValues(alpha: 0.15);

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
                            28.0,
                            AppTokens.space24,
                            AppTokens.space24,
                          ),
                          decoration: BoxDecoration(
                            color: cardBgColor,
                            borderRadius: BorderRadius.circular(
                                AppTokens.radiusXl),
                            border: Border.all(
                                color: borderColor, width: 1.5),
                            boxShadow: AppTokens.shadowMd,
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                widget.title,
                                textAlign: TextAlign.center,
                                style: AppTokens.displayMd.copyWith(
                                  color: AppTokens.textFor(context),
                                  fontWeight: FontWeight.w800,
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
                                Divider(color: borderColor),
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

class _ZapWordmark extends StatelessWidget {
  const _ZapWordmark();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: AppTokens.glow(AppTokens.signalBlue, 32),
          ),
          child: Image.asset(
            'assets/icons/zap_logo_mark_transparent.png',
            width: 72,
            height: 72,
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        Text(
          'Zap',
          textAlign: TextAlign.center,
          style: AppTokens.displayMd.copyWith(
            fontWeight: FontWeight.w900,
            color: AppTokens.textFor(context),
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}

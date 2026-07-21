import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/widgets/auth_shell_wordmark.dart';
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
                    const ZapWordmark(),
                    const SizedBox(height: AppTokens.space32),
                    _AuthCard(
                      title: widget.title,
                      subtitle: widget.subtitle,
                      sideBorderColor: sideBorderColor,
                      cardBgColor: cardBgColor,
                      form: widget.form,
                      footer: widget.footer,
                    ),
                    if (widget.showLegalFooter) ...[
                      const SizedBox(height: AppTokens.space24),
                      _LegalFooter(sideBorderColor: sideBorderColor),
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

// ─── Auth card ───────────────────────────────────────────────────────────────

class _AuthCard extends StatelessWidget {
  const _AuthCard({
    required this.title,
    required this.subtitle,
    required this.sideBorderColor,
    required this.cardBgColor,
    required this.form,
    required this.footer,
  });

  final String title;
  final String subtitle;
  final Color sideBorderColor;
  final Color cardBgColor;
  final Widget form;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTokens.radiusXl),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.space24,
            0,
            AppTokens.space24,
            AppTokens.space24,
          ),
          decoration: BoxDecoration(
            color: cardBgColor,
            borderRadius: BorderRadius.circular(AppTokens.radiusXl),
            border: Border(
              top: BorderSide(
                color: AppTokens.signalBlue.withValues(alpha: 0.55),
                width: 2,
              ),
              left: BorderSide(color: sideBorderColor, width: 1),
              right: BorderSide(color: sideBorderColor, width: 1),
              bottom: BorderSide(color: sideBorderColor, width: 1),
            ),
            boxShadow: [
              ...AppTokens.shadowMd,
              BoxShadow(
                color: AppTokens.signalBlue.withValues(alpha: 0.08),
                blurRadius: 40,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 3,
                  margin: const EdgeInsets.only(
                      top: AppTokens.space16, bottom: AppTokens.space20),
                  decoration: BoxDecoration(
                    color: AppTokens.signalBlue.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTokens.displayMd.copyWith(
                  color: AppTokens.textFor(context),
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: AppTokens.space8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: AppTokens.bodyMd.copyWith(
                  color: AppTokens.mutedTextFor(context),
                ),
              ),
              const SizedBox(height: AppTokens.space24),
              form,
              if (footer != null) ...[
                const SizedBox(height: AppTokens.space24),
                Divider(color: sideBorderColor, thickness: 1),
                const SizedBox(height: AppTokens.space16),
                footer!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Legal footer ────────────────────────────────────────────────────────────

class _LegalFooter extends StatelessWidget {
  const _LegalFooter({required this.sideBorderColor});
  final Color sideBorderColor;

  @override
  Widget build(BuildContext context) {
    return Row(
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
    );
  }
}

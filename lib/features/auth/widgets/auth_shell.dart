import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/auth/widgets/auth_aura_background.dart';
import 'package:zap/features/auth/widgets/auth_card.dart';
import 'package:zap/features/auth/widgets/auth_legal_footer.dart';

/// Clean, responsive shell for all auth screens.
///
/// Provides ambient aurora styling, keyboard-safe scrolling, and smooth,
/// non-breaking entrance animations without layout jumps or GPU lag.
class AuthShell extends StatefulWidget {
  final String title;
  final String subtitle;
  final Widget form;
  final Widget? footer;
  final bool showLegalFooter;
  final bool showBrand;
  final Object? transitionKey;

  const AuthShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.form,
    this.footer,
    this.showLegalFooter = true,
    this.showBrand = true,
    this.transitionKey,
  });

  @override
  State<AuthShell> createState() => _AuthShellState();
}

class _AuthShellState extends State<AuthShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: AppMotion.normal,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: AppMotion.ease,
    );
    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.backgroundFor(context),
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AuthAuraBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.space20,
                  vertical: AppTokens.space24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AuthCard(
                          title: widget.title,
                          subtitle: widget.subtitle,
                          form: widget.form,
                          footer: widget.footer,
                          showBrand: widget.showBrand,
                          transitionKey: widget.transitionKey,
                        ),
                        if (widget.showLegalFooter) ...[
                          const SizedBox(height: AppTokens.space16),
                          const AuthLegalFooter(),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

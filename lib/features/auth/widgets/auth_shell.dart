import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/auth/widgets/auth_background.dart';
import 'package:zap/features/auth/widgets/auth_header.dart';
import 'package:zap/features/auth/widgets/auth_legal_footer.dart';

/// Clean, seamless page shell for all auth screens.
///
/// Top-left branding, bold left-aligned headlines, a cropped background
/// wordmark, and a fluid layout.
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
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.isReduced(context)) {
      _entranceController.value = 1.0;
    }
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
          AuthBackground(
            keyboardVisible: MediaQuery.viewInsetsOf(context).bottom > 0,
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.space24,
                  vertical: AppTokens.space20,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppTokens.space12),
                        Semantics(
                          header: true,
                          child: AuthHeader(
                            title: widget.title,
                            subtitle: widget.subtitle,
                            showBrand: widget.showBrand,
                          ),
                        ),
                        const SizedBox(height: AppTokens.space24),
                        widget.form,
                        if (widget.footer != null) ...[
                          const SizedBox(height: AppTokens.space24),
                          widget.footer!,
                        ],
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

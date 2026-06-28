import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/utils/support_actions.dart';

class AuthShell extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return AppScaffold(
      ambient: AmbientMode.breathe,
      padding: EdgeInsets.zero,
      safeArea: false,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space24,
              vertical: AppTokens.space32,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppTokens.space40),
                  const _ZapWordmark(),
                  const SizedBox(height: AppTokens.space24),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTokens.displayMd.copyWith(
                      color: AppTokens.textFor(context),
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
                  const SizedBox(height: AppTokens.space32),
                  form,
                  if (footer != null) ...[
                    const SizedBox(height: AppTokens.space20),
                    footer!,
                  ],
                  if (showLegalFooter) ...[
                    const SizedBox(height: AppTokens.space32),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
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
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppTokens.signalBlue.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            boxShadow: AppTokens.glow(AppTokens.signalBlue, 28),
          ),
          child: const Icon(
            LucideIcons.zap,
            size: 34,
            color: AppTokens.signalBlue,
          ),
        ),
        const SizedBox(height: AppTokens.space16),
        Text(
          'Zap',
          textAlign: TextAlign.center,
          style: AppTokens.hero.copyWith(color: AppTokens.textFor(context)),
        ),
      ],
    );
  }
}

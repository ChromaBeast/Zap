import 'dart:ui';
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
    final isDark = AppTokens.isDark(context);
    final cardBgColor = AppTokens.cardFor(context).withValues(alpha: isDark ? 0.65 : 0.85);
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _ZapWordmark(),
                const SizedBox(height: AppTokens.space32),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppTokens.radiusXl),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.space24,
                        vertical: AppTokens.space32,
                      ),
                      decoration: BoxDecoration(
                        color: cardBgColor,
                        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
                        border: Border.all(color: borderColor, width: 1.5),
                        boxShadow: AppTokens.shadowMd,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: AppTokens.displayMd.copyWith(
                              color: AppTokens.textFor(context),
                              fontWeight: FontWeight.w800,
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
                            Divider(color: borderColor),
                            const SizedBox(height: AppTokens.space16),
                            footer!,
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                if (showLegalFooter) ...[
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
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppTokens.signalBlue.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            boxShadow: AppTokens.glow(AppTokens.signalBlue, 24),
          ),
          child: const Icon(
            LucideIcons.zap,
            size: 28,
            color: AppTokens.signalBlue,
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

import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/utils/support_actions.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const _sections = [
    (
      'Zap privacy policy',
      'Last updated: March 2026\n\nZap uses your device permissions only for transfer-related features. Shared files move directly between devices and are not stored on our servers.',
    ),
    (
      'Information we collect',
      'Camera access is used only for QR scanning. Local network and storage access are used only to discover devices and transfer files that you choose to send or receive.',
    ),
    (
      'Data security',
      'Files are transferred directly between peers and are encrypted in transit. Zap does not inspect or keep the contents of the files you transfer.',
    ),
    (
      'Third-Party Services',
      'Firebase is used for authentication, signaling, and related app services. Those services may process basic account or operational data needed to run the app.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      ambient: AmbientMode.breathe,
      ambientColor: AppTokens.signalPurple,
      padding: EdgeInsets.zero,
      safeArea: false,
      appBar: const AppAppBar(titleText: 'Privacy policy'),
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.space20,
                AppTokens.space16,
                AppTokens.space20,
                AppTokens.space32,
              ),
              sliver: SliverList.list(
                children: [
                  for (final section in _sections) ...[
                    _PrivacySection(title: section.$1, body: section.$2),
                    const SizedBox(height: AppTokens.space24),
                  ],
                  const _ContactCard(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacySection extends StatelessWidget {
  final String title;
  final String body;

  const _PrivacySection({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 3,
          height: 24,
          margin: const EdgeInsets.only(top: 2, right: AppTokens.space12),
          decoration: BoxDecoration(
            color: AppTokens.signalBlue.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(AppTokens.rFull),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTokens.titleMd.copyWith(
                  color: AppTokens.textFor(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppTokens.space8),
              Text(
                body,
                style: AppTokens.body.copyWith(
                  color: AppTokens.mutedTextFor(context).withValues(alpha: 0.8),
                  height: 1.7,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppGlassCard(
      blur: 20,
      opacity: isDark ? 0.45 : 0.65,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Questions?',
            style: AppTokens.titleMd.copyWith(
              color: AppTokens.textFor(context),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTokens.space8),
          Text(
            SupportActions.supportEmail,
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.mutedTextFor(context).withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          AppButton(
            label: 'Copy email',
            icon: Icons.copy_rounded,
            variant: AppButtonVariant.ghost,
            onTap: SupportActions.copySupportEmail,
          ),
        ],
      ),
    );
  }
}

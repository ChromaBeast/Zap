import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/utils/support_actions.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const _sections = [
    (
      'Zap Privacy Policy',
      'Last updated: March 2026\n\nZap uses your device permissions only for transfer-related features. Shared files move directly between devices and are not stored on our servers.',
    ),
    (
      'Information We Collect',
      'Camera access is used only for QR scanning. Local network and storage access are used only to discover devices and transfer files that you choose to send or receive.',
    ),
    (
      'Data Security',
      'Files are transferred directly between peers and are encrypted in transit. Zap does not inspect or keep the contents of the files you transfer.',
    ),
    (
      'Third-Party Services',
      'Firebase is used for authentication, signaling, and related app services. Those services may process basic account or operational data needed to run the app.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ZapScaffold(
      ambient: AmbientMode.none,
      padding: EdgeInsets.zero,
      safeArea: false,
      appBar: const ZapAppBar(titleText: 'Privacy Policy'),
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                ZapTokens.space20,
                ZapTokens.space16,
                ZapTokens.space20,
                ZapTokens.space32,
              ),
              sliver: SliverList.list(
                children: [
                  for (final section in _sections) ...[
                    _PrivacySection(title: section.$1, body: section.$2),
                    const SizedBox(height: ZapTokens.space24),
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
          margin: const EdgeInsets.only(top: 2, right: ZapTokens.space12),
          decoration: BoxDecoration(
            color: ZapTokens.signalBlue.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(ZapTokens.rFull),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: ZapTokens.titleMd.copyWith(
                  color: ZapTokens.textFor(context),
                ),
              ),
              const SizedBox(height: ZapTokens.space8),
              Text(
                body,
                style: ZapTokens.body.copyWith(
                  color: ZapTokens.mutedTextFor(context),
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
    return ZapCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Questions?',
            style:
                ZapTokens.titleMd.copyWith(color: ZapTokens.textFor(context)),
          ),
          const SizedBox(height: ZapTokens.space8),
          Text(
            SupportActions.supportEmail,
            style: ZapTokens.bodyMd.copyWith(
              color: ZapTokens.mutedTextFor(context),
            ),
          ),
          const SizedBox(height: ZapTokens.space16),
          ZapButton(
            label: 'Copy Email',
            icon: Icons.copy_rounded,
            variant: ZapButtonVariant.ghost,
            onTap: SupportActions.copySupportEmail,
          ),
        ],
      ),
    );
  }
}

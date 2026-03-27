import 'package:flutter/material.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/features/profile/utils/support_actions.dart';
import 'package:unishare_app/shared/widgets/surfaces/app_screen_background.dart';
import 'package:unishare_app/shared/widgets/surfaces/custom_app_bar.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppScreenBackground(
        child: SafeArea(
          child: Column(
            children: [
              const CustomAppBar(
                title: 'Privacy Policy',
                implyLeading: true,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PolicyCard(
                        children: [
                          _IntroBlock(
                            title: 'UniShare Privacy Policy',
                            subtitle: 'Last updated: March 2026',
                            body:
                                'UniShare uses your device permissions only for transfer-related features. Shared files move directly between devices and are not stored on our servers.',
                          ),
                          const _PolicySection(
                            title: 'Information We Collect',
                            body:
                                'Camera access is used only for QR scanning. Local network and storage access are used only to discover devices and transfer files that you choose to send or receive.',
                          ),
                          const _PolicySection(
                            title: 'Data Security',
                            body:
                                'Files are transferred directly between peers and are encrypted in transit. UniShare does not inspect or keep the contents of the files you transfer.',
                          ),
                          const _PolicySection(
                            title: 'Third-Party Services',
                            body:
                                'Firebase is used for authentication, signaling, and related app services. Those services may process basic account or operational data needed to run the app.',
                          ),
                          const _PolicySection(
                            title: 'Policy Updates',
                            body:
                                'If this policy changes, the updated version will be published with a new date so you can review it before continuing to use the app.',
                          ),
                          _ContactBlock(
                            email: SupportActions.supportEmail,
                            onCopy: SupportActions.copySupportEmail,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PolicyCard extends StatelessWidget {
  final List<Widget> children;

  const _PolicyCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.82),
        ),
      ),
      child: Column(children: children),
    );
  }
}

class _IntroBlock extends StatelessWidget {
  final String title;
  final String subtitle;
  final String body;

  const _IntroBlock({
    required this.title,
    required this.subtitle,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(subtitle, style: textTheme.bodySmall),
        const SizedBox(height: 16),
        Text(body, style: textTheme.bodyMedium?.copyWith(height: 1.45)),
      ],
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String body;

  const _PolicySection({
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(body, style: textTheme.bodyMedium?.copyWith(height: 1.45)),
        ],
      ),
    );
  }
}

class _ContactBlock extends StatelessWidget {
  final String email;
  final VoidCallback onCopy;

  const _ContactBlock({
    required this.email,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Contact',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            'Questions about privacy can be sent to $email.',
            style:
                Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: onCopy,
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy support email'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primaryColor,
              side: const BorderSide(color: AppTheme.primaryColor),
            ),
          ),
        ],
      ),
    );
  }
}

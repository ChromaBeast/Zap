import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/profile/utils/support_actions.dart';
import 'package:zap/features/profile/controllers/profile_feature_state.dart';
import 'package:zap/features/profile/widgets/sheets/profile_sheet_action_tile.dart';
import 'package:zap/features/profile/widgets/sheets/profile_sheet_scaffold.dart';

class HelpSupportSheet extends StatelessWidget {
  const HelpSupportSheet({super.key});

  static void show() {
    AppResources.bottomSheet(
      const HelpSupportSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppResources.find<ProfileFeatureState>();
    return ProfileSheetScaffold(
      title: 'Help & Support',
      subtitle: 'Quick answers, privacy, and contact options',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileSheetActionTile(
            icon: Icons.mail_outline_rounded,
            title: 'Support Email',
            subtitle: SupportActions.supportEmail,
            trailing: const Icon(Icons.copy_rounded),
            onTap: SupportActions.copySupportEmail,
          ),
          ProfileSheetActionTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            subtitle: 'See how AppResources handles permissions and transfer data',
            onTap: () {
              AppResources.back<void>();
              SupportActions.openPrivacyPolicy();
            },
          ),
          const SizedBox(height: 8),
          Text(
            'FAQ',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          const _FaqTile(
            question: 'How does AppResources transfer files?',
            answer:
                'Files are sent directly between devices. Firebase helps with account and connection setup, but your file contents are not uploaded as part of the transfer flow.',
          ),
          const _FaqTile(
            question: 'Why might I need notification access?',
            answer:
                'Notifications let AppResources alert you about incoming transfer requests and progress updates while you are using other apps.',
          ),
          const _FaqTile(
            question: 'Where do my received files go?',
            answer:
                'Received files are stored on your device using the destination chosen during the transfer flow or the platform-default download location.',
          ),
          const SizedBox(height: 8),
          AppSignalBuilder(() {
            final version = controller.appVersion.value.trim();
            if (version.isEmpty) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'AppResources v$version',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  final String question;
  final String answer;

  const _FaqTile({
    required this.question,
    required this.answer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Text(
          question,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        children: [
          Text(
            answer,
            style:
                Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
        ],
      ),
    );
  }
}

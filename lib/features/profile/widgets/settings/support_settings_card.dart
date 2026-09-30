import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/utils/support_actions.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/profile/widgets/settings/settings_hairline_divider.dart';

class SupportSettingsCard extends StatelessWidget {
  const SupportSettingsCard({super.key});

  Future<void> _reportIssue(BuildContext context) async {
    final locale = Localizations.localeOf(context).toString();
    final version = await _appVersion();
    final body = [
      'App version: $version',
      'Platform: ${Platform.operatingSystem}',
      'Locale: $locale',
    ].join('\n');
    final uri = Uri.parse(
      'mailto:${SupportActions.supportEmail}'
      '?subject=${Uri.encodeComponent('Zap — Issue report')}'
      '&body=${Uri.encodeComponent(body)}',
    );
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        throw StateError('No mail client handled the link.');
      }
    } catch (e) {
      Zap.log('SupportSettingsCard: failed to open mail client: $e');
      SupportActions.copySupportEmail();
    }
  }

  Future<String> _appVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return '${info.version}+${info.buildNumber}';
    } catch (e) {
      Zap.log('SupportSettingsCard: failed to load app version: $e');
      return 'unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      elevated: true,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          AppSettingsTile(
            icon: Icons.headset_mic_outlined,
            title: 'Contact support',
            subtitle: SupportActions.supportEmail,
            trailing: const Icon(Icons.copy_rounded, size: 18),
            onTap: SupportActions.copySupportEmail,
          ),
          const SettingsHairlineDivider(),
          AppSettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy policy',
            subtitle: 'Read our privacy commitments',
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: SupportActions.openPrivacyPolicy,
          ),
          const SettingsHairlineDivider(),
          AppSettingsTile(
            icon: Icons.bug_report_outlined,
            title: 'Report an issue',
            subtitle: 'Send logs or feedback via email',
            trailing: const Icon(Icons.open_in_new_rounded, size: 18),
            onTap: () => _reportIssue(context),
          ),
          const SettingsHairlineDivider(),
          AppSettingsTile(
            icon: Icons.info_outline_rounded,
            title: 'About Zap',
            subtitle: 'Version and legal information',
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Zap',
              applicationVersion: '2.0.0',
              applicationIcon: const FlutterLogo(size: 40),
              applicationLegalese: '© 2026 Zap Authors',
            ),
          ),
        ],
      ),
    );
  }
}

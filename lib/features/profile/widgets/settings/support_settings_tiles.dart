import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/utils/platform_detector.dart';

import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/utils/support_actions.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/profile/widgets/settings/settings_hairline_divider.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// Support, privacy policy, issue report and About rows.
class SupportSettingsTiles extends StatelessWidget {
  const SupportSettingsTiles({super.key});

  Future<void> _reportIssue(BuildContext context) async {
    final locale = Localizations.localeOf(context).toString();
    final version = await _appVersion();
    final body = [
      'App version: $version',
      'Platform: ${PlatformDetector.platformName}',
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
      Zap.log('SupportSettingsTiles: failed to open mail client: $e');
      SupportActions.copySupportEmail();
    }
  }

  Future<String> _appVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return '${info.version}+${info.buildNumber}';
    } catch (e) {
      Zap.log('SupportSettingsTiles: failed to load app version: $e');
      return 'unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppSettingsTile(
          icon: LucideIcons.headset,
          title: AppCopy.text('uid3dc12ac'),
          subtitle: SupportActions.supportEmail,
          trailing: Icon(LucideIcons.copy,
              size: 18, color: AppTokens.mutedTextFor(context)),
          onTap: SupportActions.copySupportEmail,
        ),
        const SettingsHairlineDivider(),
        AppSettingsTile(
          icon: LucideIcons.shield_question_mark,
          title: AppCopy.text('ui37cb16ff'),
          subtitle: AppCopy.text('ui541948d9'),
          trailing: const AppSettingsChevron(),
          onTap: SupportActions.openPrivacyPolicy,
        ),
        const SettingsHairlineDivider(),
        AppSettingsTile(
          icon: LucideIcons.bug,
          title: AppCopy.text('ui51325705'),
          subtitle: AppCopy.text('uie8f636f6'),
          trailing: Icon(LucideIcons.external_link,
              size: 18, color: AppTokens.mutedTextFor(context)),
          onTap: () => _reportIssue(context),
        ),
        const SettingsHairlineDivider(),
        AppSettingsTile(
          icon: LucideIcons.info,
          title: AppCopy.text('uid98ffb79'),
          subtitle: AppCopy.text('uie0635379'),
          trailing: const AppSettingsChevron(),
          onTap: () => _showAbout(context),
        ),
      ],
    );
  }

  /// The version comes from the same source as [AppVersionLabel].
  Future<void> _showAbout(BuildContext context) async {
    String? version;
    try {
      final info = await PackageInfo.fromPlatform();
      version = info.buildNumber.isEmpty
          ? info.version
          : '${info.version}+${info.buildNumber}';
    } catch (_) {
      version = null;
    }
    if (!context.mounted) return;
    showAboutDialog(
      context: context,
      applicationName: 'Zap',
      applicationVersion: version,
      applicationIcon: const FlutterLogo(size: 40),
      applicationLegalese: AppCopy.text('uiAboutLegalese'),
    );
  }
}

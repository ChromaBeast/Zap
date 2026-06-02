import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/widgets/zap_app_bar.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_list_tile.dart';
import 'package:zap/core/widgets/zap_section_header.dart';
import 'package:zap/features/profile/widgets/settings/appearance_settings_group.dart';
import 'package:zap/features/profile/widgets/settings/transfers_settings_group.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'package:zap/features/profile/widgets/sheets/privacy_discovery_sheet.dart';
import 'package:zap/features/profile/widgets/sheets/receive_defaults_sheet.dart';

import 'package:zap/app/providers/core_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final notificationService = NotificationService.to;
    final prefs = notificationService.notificationPreferences;

    return Scaffold(
      backgroundColor: AppColors.getSurfaceAlt(context),
      appBar: const ZapAppBar(titleText: 'Settings'),
      body: AppScreenBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: ResponsiveContent(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const ZapSectionHeader(title: 'Transfers'),
                          const SizedBox(height: AppSpacing.xs),
                          const TransfersSettingsGroup(),
                          const SizedBox(height: AppSpacing.md),

                          const ZapSectionHeader(title: 'Appearance'),
                          const SizedBox(height: AppSpacing.xs),
                          const AppearanceSettingsGroup(),
                          const SizedBox(height: AppSpacing.md),

                          const ZapSectionHeader(title: 'Privacy & Trust'),
                          const SizedBox(height: AppSpacing.xs),
                          ZapCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                ZapListTile(
                                  leading: Icon(Icons.security_rounded, color: AppColors.primary),
                                  title: 'Privacy & Discovery',
                                  subtitle: 'Manage email search visibility and blocked users',
                                  onTap: () {
                                    PrivacyDiscoverySheet.show();
                                  },
                                ),
                                ZapListTile(
                                  leading: Icon(Icons.verified_user_rounded, color: AppColors.success),
                                  title: 'Receive Defaults & Trust',
                                  subtitle: 'Auto-accept rules, folders, and trusted friends',
                                  onTap: () {
                                    ReceiveDefaultsSheet.show();
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),

                          const ZapSectionHeader(title: 'Notifications'),
                          const SizedBox(height: AppSpacing.xs),
                          ZapCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                ZapListTile(
                                  leading: Icon(Icons.ring_volume_rounded, color: AppColors.warning),
                                  title: 'Transfer Requests',
                                  subtitle: 'Alert on incoming files',
                                  trailing: Switch(
                                    value: prefs.requestAlertsEnabled,
                                    onChanged: (val) async {
                                      await notificationService.updateNotificationPreferences(requestAlertsEnabled: val);
                                      setState(() {});
                                    },
                                  ),
                                ),
                                ZapListTile(
                                  leading: Icon(Icons.pending_actions_rounded, color: AppColors.info),
                                  title: 'Transfer Progress',
                                  subtitle: 'Show progress updates in notifications',
                                  trailing: Switch(
                                    value: prefs.progressAlertsEnabled,
                                    onChanged: (val) async {
                                      await notificationService.updateNotificationPreferences(progressAlertsEnabled: val);
                                      setState(() {});
                                    },
                                  ),
                                ),
                                ZapListTile(
                                  leading: Icon(Icons.check_circle_outline_rounded, color: AppColors.success),
                                  title: 'Transfer Completions',
                                  subtitle: 'Notify on completed files',
                                  trailing: Switch(
                                    value: prefs.completionAlertsEnabled,
                                    onChanged: (val) async {
                                      await notificationService.updateNotificationPreferences(completionAlertsEnabled: val);
                                      setState(() {});
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),

                          const ZapSectionHeader(title: 'Advanced / Troubleshooting'),
                          const SizedBox(height: AppSpacing.xs),
                          ZapCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                ZapListTile(
                                  leading: Icon(Icons.bug_report_rounded, color: AppColors.primary),
                                  title: 'Developer Mode',
                                  subtitle: 'Show diagnostics, route logs and quality specs',
                                  trailing: Switch(
                                    value: ref.watch(themeSettingsProvider).showDeveloperDiagnostics,
                                    onChanged: (val) async {
                                      await ref.read(themeSettingsProvider).setShowDeveloperDiagnostics(val);
                                      setState(() {});
                                    },
                                  ),
                                ),
                                ZapListTile(
                                  leading: Icon(Icons.cleaning_services_rounded, color: AppColors.error),
                                  title: 'Clear Cache',
                                  titleColor: AppColors.error,
                                  subtitle: 'Delete temporary transfer cache',
                                  onTap: () {
                                    AppToast.success('Cache cleared successfully');
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxl),
                        ],
                      ),
                    ),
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

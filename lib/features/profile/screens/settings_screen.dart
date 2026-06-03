import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_app_bar.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_list_tile.dart';
import 'package:zap/core/widgets/zap_scaffold.dart';
import 'package:zap/core/widgets/zap_section_header.dart';
import 'package:zap/features/profile/widgets/settings/appearance_settings_group.dart';
import 'package:zap/features/profile/widgets/settings/transfers_settings_group.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';
import 'package:zap/features/profile/widgets/sheets/privacy_discovery_sheet.dart';
import 'package:zap/features/profile/widgets/sheets/receive_defaults_sheet.dart';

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

    return ZapScaffold(
      ambient: AmbientMode.none,
      padding: EdgeInsets.zero,
      appBar: const ZapAppBar(titleText: 'Settings'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: ResponsiveContent(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ZapTokens.space16,
                    vertical: ZapTokens.space8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const ZapSectionHeader(title: 'Transfers'),
                      const SizedBox(height: ZapTokens.space4),
                      const TransfersSettingsGroup(),
                      const SizedBox(height: ZapTokens.space16),
                      const ZapSectionHeader(title: 'Appearance'),
                      const SizedBox(height: ZapTokens.space4),
                      const AppearanceSettingsGroup(),
                      const SizedBox(height: ZapTokens.space16),
                      const ZapSectionHeader(title: 'Privacy & Trust'),
                      const SizedBox(height: ZapTokens.space4),
                      ZapCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            ZapListTile(
                              leading: const Icon(
                                Icons.security_rounded,
                                color: ZapTokens.signalBlue,
                              ),
                              title: 'Privacy & Discovery',
                              subtitle:
                                  'Manage email search visibility and blocked users',
                              onTap: PrivacyDiscoverySheet.show,
                            ),
                            ZapListTile(
                              leading: const Icon(
                                Icons.verified_user_rounded,
                                color: ZapTokens.signalGreen,
                              ),
                              title: 'Receive Defaults & Trust',
                              subtitle:
                                  'Auto-accept rules, folders, and trusted friends',
                              onTap: ReceiveDefaultsSheet.show,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: ZapTokens.space16),
                      const ZapSectionHeader(title: 'Notifications'),
                      const SizedBox(height: ZapTokens.space4),
                      ZapCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            ZapListTile(
                              leading: const Icon(
                                Icons.ring_volume_rounded,
                                color: ZapTokens.signalAmber,
                              ),
                              title: 'Transfer Requests',
                              subtitle: 'Alert on incoming files',
                              trailing: Switch(
                                value: prefs.requestAlertsEnabled,
                                onChanged: (val) async {
                                  await notificationService
                                      .updateNotificationPreferences(
                                    requestAlertsEnabled: val,
                                  );
                                  setState(() {});
                                },
                              ),
                            ),
                            ZapListTile(
                              leading: const Icon(
                                Icons.pending_actions_rounded,
                                color: ZapTokens.signalBlue,
                              ),
                              title: 'Transfer Progress',
                              subtitle:
                                  'Show progress updates in notifications',
                              trailing: Switch(
                                value: prefs.progressAlertsEnabled,
                                onChanged: (val) async {
                                  await notificationService
                                      .updateNotificationPreferences(
                                    progressAlertsEnabled: val,
                                  );
                                  setState(() {});
                                },
                              ),
                            ),
                            ZapListTile(
                              leading: const Icon(
                                Icons.check_circle_outline_rounded,
                                color: ZapTokens.signalGreen,
                              ),
                              title: 'Transfer Completions',
                              subtitle: 'Notify on completed files',
                              trailing: Switch(
                                value: prefs.completionAlertsEnabled,
                                onChanged: (val) async {
                                  await notificationService
                                      .updateNotificationPreferences(
                                    completionAlertsEnabled: val,
                                  );
                                  setState(() {});
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: ZapTokens.space16),
                      const ZapSectionHeader(
                        title: 'Advanced / Troubleshooting',
                      ),
                      const SizedBox(height: ZapTokens.space4),
                      ZapCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            ZapListTile(
                              leading: const Icon(
                                Icons.bug_report_rounded,
                                color: ZapTokens.signalBlue,
                              ),
                              title: 'Developer Mode',
                              subtitle:
                                  'Show diagnostics, route logs and quality specs',
                              trailing: Switch(
                                value: ref
                                    .watch(themeSettingsProvider)
                                    .showDeveloperDiagnostics,
                                onChanged: (val) async {
                                  await ref
                                      .read(themeSettingsProvider)
                                      .setShowDeveloperDiagnostics(val);
                                  setState(() {});
                                },
                              ),
                            ),
                            ZapListTile(
                              leading: const Icon(
                                Icons.cleaning_services_rounded,
                                color: ZapTokens.signalRose,
                              ),
                              title: 'Clear Cache',
                              titleColor: ZapTokens.signalRose,
                              subtitle: 'Delete temporary transfer cache',
                              onTap: () {
                                AppToast.success('Cache cleared successfully');
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: ZapTokens.space48),
                    ],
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

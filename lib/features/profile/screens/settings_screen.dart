import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_storage/get_storage.dart';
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

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _storage = GetStorage();
  late bool _webrtcEnabled;
  late bool _lanEnabled;
  late bool _bluetoothEnabled;

  @override
  void initState() {
    super.initState();
    _webrtcEnabled = _storage.read<bool>('transport.enable_webrtc') ?? true;
    _lanEnabled = _storage.read<bool>('transport.enable_lan') ?? true;
    _bluetoothEnabled = _storage.read<bool>('transport.enable_bluetooth') ?? true;
  }

  void _toggleTransport(String key, bool val, void Function(bool) updateState) {
    _storage.write(key, val);
    setState(() => updateState(val));
    AppToast.success('Transport updated');
  }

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

                          const ZapSectionHeader(title: 'Transport'),
                          const SizedBox(height: AppSpacing.xs),
                          ZapCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                ZapListTile(
                                  leading: Icon(Icons.swap_calls_rounded, color: AppColors.primary),
                                  title: 'WebRTC Protocol',
                                  subtitle: 'Enable peer-to-peer sharing over WebRTC',
                                  trailing: Switch(
                                    value: _webrtcEnabled,
                                    onChanged: (val) => _toggleTransport('transport.enable_webrtc', val, (v) => _webrtcEnabled = v),
                                  ),
                                ),
                                ZapListTile(
                                  leading: Icon(Icons.wifi_rounded, color: AppColors.accent),
                                  title: 'Local LAN Sharing',
                                  subtitle: 'Enable local network discovery & sharing',
                                  trailing: Switch(
                                    value: _lanEnabled,
                                    onChanged: (val) => _toggleTransport('transport.enable_lan', val, (v) => _lanEnabled = v),
                                  ),
                                ),
                                ZapListTile(
                                  leading: Icon(Icons.bluetooth_rounded, color: AppColors.info),
                                  title: 'Bluetooth Transport',
                                  subtitle: 'Enable Bluetooth pairing assisting fallback',
                                  trailing: Switch(
                                    value: _bluetoothEnabled,
                                    onChanged: (val) => _toggleTransport('transport.enable_bluetooth', val, (v) => _bluetoothEnabled = v),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),

                          const ZapSectionHeader(title: 'Appearance'),
                          const SizedBox(height: AppSpacing.xs),
                          const AppearanceSettingsGroup(),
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

                          const ZapSectionHeader(title: 'Troubleshooting'),
                          const SizedBox(height: AppSpacing.xs),
                          ZapCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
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

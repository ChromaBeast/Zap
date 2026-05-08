import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/profile/screens/profile_screen_actions.dart';
import 'package:zap/features/profile/widgets/dialogs/edit_name_dialog.dart';
import 'package:zap/features/profile/widgets/display/profile_header.dart';
import 'package:zap/features/profile/widgets/display/profile_stats_row.dart';
import 'package:zap/features/profile/widgets/display/storage_card.dart';
import 'package:zap/features/profile/widgets/settings/settings_tile.dart';
import 'package:zap/features/profile/widgets/sheets/data_storage_sheet.dart';
import 'package:zap/features/profile/widgets/sheets/help_support_sheet.dart';
import 'package:zap/features/profile/widgets/sheets/my_devices_sheet.dart';
import 'package:zap/features/profile/widgets/sheets/notification_settings_sheet.dart';
import 'package:zap/features/profile/widgets/sheets/personal_automation_sheet.dart';
import 'package:zap/features/profile/widgets/sheets/privacy_discovery_sheet.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_service.dart';
import 'package:zap/shared/utils/asset_directory.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/shared/widgets/surfaces/custom_app_bar.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(profileServicesProvider);
    final ctrl = ref.watch(profileStateProvider);
    return ListenableBuilder(
      listenable: ctrl,
      builder: (context, _) {
        final user = ref.watch(authServiceProvider).currentUser;
        final userName = user?.displayName ?? 'Zap User';
        final userEmail = user?.email ?? 'user@example.com';
        final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: AppScreenBackground(
            child: SafeArea(
              child: Column(
                children: [
                  const ResponsiveContent(
                    padding: EdgeInsets.zero,
                    child: CustomAppBar(
                      title: 'Profile',
                      implyLeading: true,
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: ResponsiveContent(
                        child: Padding(
                          padding:
                              EdgeInsets.fromLTRB(0, 8, 0, 120 + bottomInset),
                          child: Column(
                            children: [
                              ProfileHeader(
                                uid: user?.uid,
                                name: userName,
                                email: userEmail,
                                onEdit: () => showDialog(
                                  context: context,
                                  builder: (_) =>
                                      EditNameDialog(currentName: userName),
                                ),
                                onShowQr: () =>
                                    AppResources.toNamed(AppRoutes.showQr),
                              ),
                              const SizedBox(height: 24),
                              AppSignalBuilder(() => ProfileStatsRow(
                                    filesShared: ctrl.totalFiles.value,
                                    friendCount: ctrl.friendCount,
                                    deviceCount: ctrl.deviceCount,
                                  )),
                              const SizedBox(height: 24),
                              AppSignalBuilder(() => StorageCard(
                                    totalBytes: ctrl.totalBytes,
                                    totalFiles: ctrl.totalFiles.value,
                                  )),
                              const SizedBox(height: 24),
                              SettingsTile(
                                icon: Icons.devices,
                                title: 'My Devices',
                                subtitle: 'View paired devices',
                                onTap: MyDevicesSheet.show,
                              ),
                              SettingsTile(
                                leading: Image.asset(
                                  AssetDirectory.logo,
                                  width: 20,
                                  height: 20,
                                  fit: BoxFit.contain,
                                ),
                                title: 'Notifications',
                                subtitle: 'Transfer alerts and permissions',
                                onTap: NotificationSettingsSheet.show,
                              ),
                              SettingsTile(
                                icon: Icons.data_usage,
                                title: 'Data & Storage',
                                subtitle: 'View transfer stats',
                                onTap: DataStorageSheet.show,
                              ),
                              SettingsTile(
                                icon: Icons.manage_accounts_rounded,
                                title: 'Account & Data',
                                subtitle:
                                    'Export your data or permanently delete your account',
                                onTap: () =>
                                    AppResources.toNamed(AppRoutes.accountData),
                              ),
                              SettingsTile(
                                icon: Icons.settings_outlined,
                                title: 'Settings',
                                subtitle:
                                    'Theme, primary color, connection mode, and file-handling defaults',
                                onTap: () =>
                                    AppResources.toNamed(AppRoutes.settings),
                              ),
                              SettingsTile(
                                icon: Icons.privacy_tip_outlined,
                                title: 'Privacy & Discovery',
                                subtitle:
                                    'Visibility, friend requests, and blocked people',
                                onTap: PrivacyDiscoverySheet.show,
                              ),
                              SettingsTile(
                                icon: Icons.auto_mode_rounded,
                                title: 'Personal Automation',
                                subtitle:
                                    'Trusted devices, rules, and watch folders',
                                onTap: PersonalAutomationSheet.show,
                              ),
                              AppSignalBuilder(() {
                                final shorebird = AppResources.isRegistered<
                                        ShorebirdService>()
                                    ? ShorebirdService.to
                                    : null;
                                if (shorebird == null) {
                                  return const SizedBox.shrink();
                                }
                                final version = ctrl.appVersion.value;
                                return SettingsTile(
                                  icon: Icons.update,
                                  title: 'Check for Updates',
                                  subtitle:
                                      buildUpdateSubtitle(shorebird, version),
                                  onTap: () => handleUpdateTap(shorebird),
                                );
                              }),
                              SettingsTile(
                                icon: Icons.help_outline,
                                title: 'Help & Support',
                                subtitle: 'FAQ, privacy, and contact',
                                onTap: HelpSupportSheet.show,
                              ),
                              SettingsTile(
                                icon: Icons.send_rounded,
                                title: 'Send Logs',
                                subtitle: 'Share saved transfer log.txt',
                                onTap: ctrl.sendLogs,
                              ),
                              SettingsTile(
                                icon: Icons.delete_sweep_outlined,
                                title: 'Clear Logs',
                                subtitle: 'Erase saved transfer log.txt',
                                onTap: () => confirmAndClearLogs(ctrl),
                              ),
                              const SizedBox(height: 40),
                              OutlinedButton(
                                onPressed: confirmLogout,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.errorColor,
                                  side: const BorderSide(
                                    color: AppTheme.errorColor,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  minimumSize: const Size(double.infinity, 54),
                                ),
                                child: const Text(
                                  'Log Out',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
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
      },
    );
  }
}

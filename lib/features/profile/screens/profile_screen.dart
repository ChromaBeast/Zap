import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/routes/app_routes.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/features/profile/controllers/profile_controller.dart';
import 'package:unishare_app/features/profile/screens/profile_screen_actions.dart';
import 'package:unishare_app/features/profile/widgets/dialogs/edit_name_dialog.dart';
import 'package:unishare_app/features/profile/widgets/display/profile_header.dart';
import 'package:unishare_app/features/profile/widgets/display/profile_stats_row.dart';
import 'package:unishare_app/features/profile/widgets/display/storage_card.dart';
import 'package:unishare_app/features/profile/widgets/settings/app_color_tile.dart';
import 'package:unishare_app/features/profile/widgets/settings/settings_tile.dart';
import 'package:unishare_app/features/profile/widgets/settings/theme_toggle_tile.dart';
import 'package:unishare_app/features/profile/widgets/sheets/data_storage_sheet.dart';
import 'package:unishare_app/features/profile/widgets/sheets/help_support_sheet.dart';
import 'package:unishare_app/features/profile/widgets/sheets/my_devices_sheet.dart';
import 'package:unishare_app/features/profile/widgets/sheets/notification_settings_sheet.dart';
import 'package:unishare_app/features/profile/widgets/sheets/personal_automation_sheet.dart';
import 'package:unishare_app/features/profile/widgets/sheets/privacy_discovery_sheet.dart';
import 'package:unishare_app/features/profile/widgets/sheets/receive_defaults_sheet.dart';
import 'package:unishare_app/shared/services/system/shorebird/shorebird_service.dart';
import 'package:unishare_app/shared/utils/asset_directory.dart';
import 'package:unishare_app/shared/widgets/surfaces/app_screen_background.dart';
import 'package:unishare_app/shared/widgets/surfaces/custom_app_bar.dart';
import 'package:unishare_app/shared/widgets/surfaces/responsive_content.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      builder: (ctrl) {
        final user = Get.find<AuthService>().currentUser;
        final userName = user?.displayName ?? 'UniShare User';
        final userEmail = user?.email ?? 'user@unishare.com';
        final userPhotoUrl = user?.photoURL;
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
                          padding: EdgeInsets.fromLTRB(0, 8, 0, 120 + bottomInset),
                          child: Column(
                            children: [
                              ProfileHeader(
                                name: userName,
                                email: userEmail,
                                photoUrl: userPhotoUrl,
                                onEdit: () => showDialog(
                                  context: context,
                                  builder: (_) =>
                                      EditNameDialog(currentName: userName),
                                ),
                                onShowQr: () => Get.toNamed(AppRoutes.showQr),
                              ),
                              const SizedBox(height: 24),
                              Obx(() => ProfileStatsRow(
                                    filesShared: ctrl.totalFiles.value,
                                    friendCount: ctrl.friendCount,
                                    deviceCount: ctrl.deviceCount,
                                  )),
                              const SizedBox(height: 24),
                              Obx(() => StorageCard(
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
                                  AssetDirectory.logoTransparent,
                                  width: 20,
                                  height: 20,
                                  color: AppTheme.primaryColor,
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
                                icon: Icons.download_done_rounded,
                                title: 'Receive Defaults',
                                subtitle: 'Save folder, duplicates, and auto-open',
                                onTap: ReceiveDefaultsSheet.show,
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
                              const AppColorTile(),
                              const ThemeModeTile(),
                              Obx(() {
                                final shorebird = Get.isRegistered<ShorebirdService>()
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

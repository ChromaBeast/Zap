import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/core/services/auth/auth_service.dart';
import 'package:unishare_app/core/widgets/feedback/app_toast.dart';
import 'package:unishare_app/core/widgets/dialogs/app_confirm_dialog.dart';
import 'package:unishare_app/core/utils/asset_directory.dart';
import 'package:unishare_app/features/profile/controllers/profile_controller.dart';
import 'package:unishare_app/features/profile/widgets/dialogs/edit_name_dialog.dart';
import 'package:unishare_app/features/profile/widgets/sheets/my_devices_sheet.dart';
import 'package:unishare_app/features/profile/widgets/sheets/data_storage_sheet.dart';
import 'package:unishare_app/features/profile/widgets/display/profile_stats_row.dart';
import 'package:unishare_app/features/profile/widgets/settings/theme_toggle_tile.dart';
import 'package:unishare_app/features/profile/widgets/display/profile_header.dart';
import 'package:unishare_app/features/profile/widgets/display/storage_card.dart';
import 'package:unishare_app/features/profile/widgets/settings/settings_tile.dart';
import 'package:unishare_app/core/services/shorebird/shorebird_service.dart';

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

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            title: Text(
              'Profile',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            centerTitle: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme:
                IconThemeData(color: Theme.of(context).colorScheme.onSurface),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                ProfileHeader(
                  name: userName,
                  email: userEmail,
                  photoUrl: userPhotoUrl,
                  onEdit: () => showDialog(
                    context: context,
                    builder: (_) => EditNameDialog(currentName: userName),
                  ),
                ),
                const SizedBox(height: 24),

                // Stats Row
                Obx(() => ProfileStatsRow(
                      filesShared: ctrl.totalFiles.value,
                      friendCount: ctrl.friendCount,
                      deviceCount: ctrl.deviceCount,
                    )),
                const SizedBox(height: 24),

                // Storage card
                Obx(() => StorageCard(
                      totalBytes: ctrl.totalBytes,
                      totalFiles: ctrl.totalFiles.value,
                    )),
                const SizedBox(height: 24),

                // Settings tiles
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
                  subtitle: 'Customize alerts',
                  onTap: () =>
                      AppToast.info('Notification settings coming soon'),
                ),
                SettingsTile(
                  icon: Icons.data_usage,
                  title: 'Data & Storage',
                  subtitle: 'View transfer stats',
                  onTap: DataStorageSheet.show,
                ),
                const ThemeToggleTile(),
                Obx(() {
                  final shorebird = Get.isRegistered<ShorebirdService>()
                      ? ShorebirdService.to
                      : null;
                  if (shorebird == null) return const SizedBox.shrink();
                  final patch = shorebird.currentPatchVersion.value;
                  final isChecking = shorebird.isChecking.value;
                  final version = ctrl.appVersion.value;
                  final hasVersion = version.trim().isNotEmpty;
                  return SettingsTile(
                    icon: Icons.update,
                    title: 'Check for Updates',
                    subtitle: isChecking
                        ? 'Checking...'
                        : (patch > 0
                            ? (hasVersion
                                ? 'Version $version Patch $patch'
                                : 'Patch $patch')
                            : (hasVersion
                                ? 'Version $version'
                                : 'No patches installed')),
                    onTap: () {
                      if (!isChecking) {
                        shorebird.checkForUpdate().then((_) {
                          if (shorebird.isUpdateAvailable.value ||
                              shorebird.isReadyToRestart.value) {
                            AppToast.success('Update found! Downloading...');
                          } else {
                            AppToast.info('App is up to date');
                          }
                        });
                      }
                    },
                  );
                }),
                SettingsTile(
                  icon: Icons.help_outline,
                  title: 'Help & Support',
                  subtitle: 'FAQs and contact',
                  onTap: () => AppToast.info('Help & support coming soon'),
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
                  onTap: () async {
                    final confirmed = await Get.dialog<bool>(
                      AppConfirmDialog(
                        titleText: 'Clear Logs',
                        contentText:
                            'This will erase the saved transfer log file. Continue?',
                        secondaryLabel: 'Cancel',
                        onSecondary: () => Get.back(result: false),
                        primaryLabel: 'Clear',
                        primaryFilled: false,
                        primaryDestructive: true,
                        onPrimary: () => Get.back(result: true),
                      ),
                    );

                    if (confirmed == true) {
                      await ctrl.clearLogs();
                    }
                  },
                ),
                const SizedBox(height: 40),

                OutlinedButton(
                  onPressed: () async {
                    final confirmed = await Get.dialog<bool>(
                      AppConfirmDialog(
                        titleText: 'Log Out',
                        contentText: 'Are you sure you want to log out?',
                        secondaryLabel: 'Cancel',
                        onSecondary: () => Get.back(result: false),
                        primaryLabel: 'Log Out',
                        primaryFilled: false,
                        primaryDestructive: true,
                        onPrimary: () => Get.back(result: true),
                      ),
                    );

                    if (confirmed == true) {
                      await Get.find<AuthService>().signOut();
                      // Normalize navigation through the auth gate.
                      Get.offAllNamed(AppRoutes.root);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.errorColor,
                    side: const BorderSide(color: AppTheme.errorColor),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('Log Out',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}



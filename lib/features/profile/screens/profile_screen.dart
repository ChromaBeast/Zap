import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/core/utils/file_size_formatter.dart';
import 'package:unishare_app/features/profile/controllers/profile_controller.dart';
import 'package:unishare_app/features/profile/widgets/edit_name_dialog.dart';
import 'package:unishare_app/features/profile/widgets/my_devices_sheet.dart';
import 'package:unishare_app/features/profile/widgets/data_storage_sheet.dart';
import 'package:unishare_app/features/profile/widgets/profile_stats_row.dart';
import 'package:unishare_app/features/profile/widgets/theme_toggle_tile.dart';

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
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  subtitle: 'Customize alerts',
                  onTap: () => Get.snackbar('Coming Soon',
                      'Notification settings will be available in a future update.'),
                ),
                SettingsTile(
                  icon: Icons.data_usage,
                  title: 'Data & Storage',
                  subtitle: 'View transfer stats',
                  onTap: DataStorageSheet.show,
                ),
                const ThemeToggleTile(),
                SettingsTile(
                  icon: Icons.help_outline,
                  title: 'Help & Support',
                  subtitle: 'FAQs and contact',
                  onTap: () => Get.snackbar('Coming Soon',
                      'Help content will be available in a future update.'),
                ),
                const SizedBox(height: 40),

                OutlinedButton(
                  onPressed: () {
                    Get.find<AuthService>().signOut();
                    Get.offAllNamed(AppRoutes.login);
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

// ─────────────────────────────────────────────────────────────────────────────
// ProfileHeader
// ─────────────────────────────────────────────────────────────────────────────

class ProfileHeader extends StatelessWidget {
  final String name;
  final String email;
  final String? photoUrl;
  final VoidCallback onEdit;

  const ProfileHeader({
    super.key,
    required this.name,
    required this.email,
    required this.onEdit,
    this.photoUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.primaryColor, width: 2),
              ),
              child: photoUrl != null
                  ? CircleAvatar(
                      radius: 50,
                      backgroundImage: NetworkImage(photoUrl!),
                      backgroundColor: Colors.grey,
                    )
                  : CircleAvatar(
                      radius: 50,
                      backgroundColor:
                          AppTheme.primaryColor.withValues(alpha: 0.12),
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : 'U',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: onEdit,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      width: 2,
                    ),
                  ),
                  child: const Icon(Icons.edit, color: Colors.white, size: 16),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          name,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          email,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.55),
              ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// StorageCard
// ─────────────────────────────────────────────────────────────────────────────

class StorageCard extends StatelessWidget {
  final int totalBytes;
  final int totalFiles;

  const StorageCard({
    super.key,
    required this.totalBytes,
    required this.totalFiles,
  });

  @override
  Widget build(BuildContext context) {
    final iconBg = AppTheme.primaryColor.withValues(alpha: 0.1);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.storage_outlined,
                color: AppTheme.primaryColor, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Data Moved',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  FileSizeFormatter.format(totalBytes),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
                Text(
                  'across $totalFiles transfer${totalFiles == 1 ? '' : 's'}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.55),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SettingsTile
// ─────────────────────────────────────────────────────────────────────────────

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final iconBg = AppTheme.primaryColor.withValues(alpha: 0.1);
    final textColor = Theme.of(context).colorScheme.onSurface;
    final subtitleColor = textColor.withValues(alpha: 0.55);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.primaryColor),
        ),
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: subtitleColor, fontSize: 12),
        ),
        trailing: Icon(Icons.chevron_right, color: subtitleColor),
      ),
    );
  }
}

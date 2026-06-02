import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';
import 'package:zap/core/widgets/zap_app_bar.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_list_tile.dart';
import 'package:zap/core/widgets/zap_section_header.dart';
import 'package:zap/core/widgets/zap_bottom_sheet.dart';
import 'package:zap/features/profile/widgets/dialogs/edit_name_dialog.dart';
import 'package:zap/features/profile/widgets/display/profile_header.dart';
import 'package:zap/features/profile/widgets/display/profile_stats_row.dart';
import 'package:zap/features/profile/widgets/display/storage_card.dart';
import 'package:zap/features/profile/utils/support_actions.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _showLogoutSheet(BuildContext context) {
    ZapBottomSheet.show(
      context: context,
      title: 'Confirm Log Out',
      actions: [
        ZapButton(
          label: 'Cancel',
          variant: ZapButtonVariant.ghost,
          onTap: () => Navigator.pop(context),
        ),
        ZapButton(
          label: 'Log Out',
          variant: ZapButtonVariant.destructive,
          onTap: () async {
            Navigator.pop(context);
            await Zap.find<AuthService>().signOut();
            Zap.offAllNamed(AppRoutes.root);
          },
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Text(
          'Are you sure you want to log out from Zap?',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.getTextSecondary(context),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(profileServicesProvider);
    final ctrl = ref.watch(profileStateProvider);
    final user = ref.watch(authServiceProvider).currentUser;
    final userName = user?.displayName ?? 'Zap User';
    final userEmail = user?.email ?? 'user@example.com';

    return Scaffold(
      backgroundColor: AppColors.getSurfaceAlt(context),
      appBar: const ZapAppBar(titleText: 'Profile'),
      body: AppScreenBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: ResponsiveContent(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ProfileHeader(
                            uid: user?.uid,
                            name: userName,
                            email: userEmail,
                            onEdit: () => showDialog(
                              context: context,
                              builder: (_) => EditNameDialog(currentName: userName),
                            ),
                            onShowQr: () => Zap.toNamed(AppRoutes.showQr),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ProfileStatsRow(
                            filesShared: ctrl.totalFiles.value,
                            friendCount: ctrl.friendCount,
                            deviceCount: ctrl.deviceCount,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          StorageCard(
                            totalBytes: ctrl.totalBytes,
                            totalFiles: ctrl.totalFiles.value,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppSignalBuilder(() {
                            if (!Zap.isRegistered<DeviceService>()) return const SizedBox.shrink();
                            final ds = Zap.find<DeviceService>();
                            final devices = ds.myDevices;
                            if (devices.isEmpty) return const SizedBox.shrink();

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ZapSectionHeader(
                                  title: 'My Devices',
                                  actionLabel: 'Add Device',
                                  onAction: () => Zap.toNamed(AppRoutes.showQr),
                                ),
                                ZapCard(
                                  padding: EdgeInsets.zero,
                                  child: Column(
                                    children: devices.map((d) {
                                      IconData icon = Icons.devices;
                                      if (d.os == 'android') icon = Icons.phone_android;
                                      if (d.os == 'ios') icon = Icons.phone_iphone;
                                      if (d.os == 'windows') icon = Icons.laptop_windows;
                                      if (d.os == 'macos') icon = Icons.laptop_mac;
                                      return ZapListTile(
                                        leading: Icon(icon, color: AppColors.primary),
                                        title: d.name,
                                        subtitle: 'Last seen ${d.isRecentlyActive ? "Active now" : "Offline"}',
                                        trailing: IconButton(
                                          icon: const Icon(Icons.close_rounded),
                                          color: AppColors.error,
                                          onPressed: () async {
                                            final confirmed = await Zap.dialog<bool>(
                                              AppConfirmDialog(
                                                titleText: 'Remove device',
                                                contentText: 'Remove ${d.name}?',
                                                secondaryLabel: 'Cancel',
                                                onSecondary: () => Zap.back(result: false),
                                                primaryLabel: 'Remove',
                                                primaryFilled: false,
                                                primaryDestructive: true,
                                                onPrimary: () => Zap.back(result: true),
                                              ),
                                            );
                                            if (confirmed == true) {
                                              await ds.removeDeviceById(d.id);
                                              AppToast.success('Device removed');
                                            }
                                          },
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ],
                            );
                          }),
                          const SizedBox(height: AppSpacing.md),
                          const ZapSectionHeader(title: 'Actions'),
                          ZapCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                ZapListTile(
                                  leading: Icon(Icons.settings_outlined, color: AppColors.primary),
                                  title: 'Settings',
                                  trailing: Icon(Icons.chevron_right_rounded, color: AppColors.getTextSecondary(context)),
                                  onTap: () => Zap.toNamed(AppRoutes.settings),
                                ),
                                ZapListTile(
                                  leading: Icon(Icons.manage_accounts_rounded, color: AppColors.accent),
                                  title: 'Account & Data',
                                  trailing: Icon(Icons.chevron_right_rounded, color: AppColors.getTextSecondary(context)),
                                  onTap: () => Zap.toNamed(AppRoutes.accountData),
                                ),
                                ZapListTile(
                                  leading: Icon(Icons.privacy_tip_outlined, color: AppColors.info),
                                  title: 'Privacy Policy',
                                  trailing: Icon(Icons.chevron_right_rounded, color: AppColors.getTextSecondary(context)),
                                  onTap: SupportActions.openPrivacyPolicy,
                                ),
                                ZapListTile(
                                  leading: Icon(Icons.help_outline, color: AppColors.warning),
                                  title: 'Help & Feedback',
                                  trailing: Icon(Icons.chevron_right_rounded, color: AppColors.getTextSecondary(context)),
                                  onTap: () => Zap.toNamed(AppRoutes.settings),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          ZapButton(
                            label: 'Log Out',
                            variant: ZapButtonVariant.destructive,
                            fullWidth: true,
                            onTap: () => _showLogoutSheet(context),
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
  }
}

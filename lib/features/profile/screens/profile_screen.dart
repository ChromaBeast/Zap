import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/profile/utils/support_actions.dart';
import 'package:zap/features/profile/widgets/dialogs/edit_name_dialog.dart';
import 'package:zap/features/profile/widgets/profile_device_card.dart';
import 'package:zap/features/profile/widgets/profile_widgets.dart';
import 'package:zap/features/profile/widgets/display/storage_card.dart';
import 'package:zap/features/profile/widgets/sheets/device_pairing_sheet.dart';
import 'package:zap/features/profile/widgets/sheets/all_devices_sheet.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await ZapConfirmSheet.show<void>(
      context: context,
      title: 'Log Out',
      body: 'Sign out of Zap on this device?',
      confirmLabel: 'Log Out',
      destructive: true,
      onConfirm: () async {
        await Zap.find<AuthService>().signOut();
        Zap.offAllNamed(AppRoutes.root);
      },
    );
  }

  Future<void> _confirmRemoveDevice(
    BuildContext context,
    DeviceService service,
    String id,
    String name,
  ) async {
    await ZapConfirmSheet.show<void>(
      context: context,
      title: 'Remove Device',
      body: 'Remove $name from your trusted devices?',
      confirmLabel: 'Remove',
      destructive: true,
      onConfirm: () async {
        await service.removeDeviceById(id);
        AppToast.success('Device removed');
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(profileServicesProvider);
    final ctrl = ref.watch(profileStateProvider);
    final user = ref.watch(authServiceProvider).currentUser;
    final userName = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!.trim()
        : 'Zap User';
    final userEmail = user?.email ?? 'user@example.com';
    final username =
        userEmail.contains('@') ? userEmail.split('@').first : userEmail;

    return ZapScaffold(
      ambient: AmbientMode.breathe,
      ambientColor: ZapTokens.signalPurple,
      dynamicColor: true,
      padding: EdgeInsets.zero,
      safeArea: false,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                ZapTokens.space20,
                ZapTokens.space12,
                ZapTokens.space20,
                ZapTokens.space40,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  ProfileHero(
                    name: userName,
                    username: username,
                    imageUrl: user?.photoURL,
                    onEdit: () => showDialog(
                      context: context,
                      builder: (_) => EditNameDialog(currentName: userName),
                    ),
                    onSettings: () => Zap.toNamed(AppRoutes.settings),
                  ),
                  const SizedBox(height: ZapTokens.space24),
                  StorageCard(
                    totalBytes: ctrl.totalBytes,
                    totalFiles: ctrl.totalFiles.value,
                    friendCount: ctrl.friendCount,
                    deviceCount: ctrl.deviceCount,
                  ),
                  const SizedBox(height: ZapTokens.space24),
                  AppSignalBuilder(() {
                    if (!Zap.isRegistered<DeviceService>()) {
                      return const SizedBox.shrink();
                    }
                    final service = Zap.find<DeviceService>();
                    final devices = service.myDevices;
                    if (devices.isEmpty) return const SizedBox.shrink();

                    final displayedDevices = devices.take(2).toList();
                    final hasMore = devices.length > 2;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ZapSectionHeader(
                          title: 'My Devices',
                          action: 'Add',
                          onAction: () => DevicePairingSheet.show(context),
                        ),
                        const SizedBox(height: ZapTokens.space8),
                        for (final device in displayedDevices) ...[
                          ProfileDeviceCard(
                            name: device.name,
                            os: device.os,
                            active: device.isRecentlyActive,
                            onRemove: () => _confirmRemoveDevice(
                              context,
                              service,
                              device.id,
                              device.name,
                            ),
                          ),
                          const SizedBox(height: ZapTokens.space12),
                        ],
                        if (hasMore) ...[
                          const SizedBox(height: ZapTokens.space4),
                          Center(
                            child: TextButton.icon(
                              onPressed: () => AllDevicesSheet.show(
                                context,
                                devices,
                                service,
                                _confirmRemoveDevice,
                              ),
                              icon: const Icon(Icons.devices_other_rounded, size: 16),
                              label: Text('View All Devices (${devices.length})'),
                            ),
                          ),
                          const SizedBox(height: ZapTokens.space12),
                        ],
                      ],
                    );
                  }),
                  const ZapSectionHeader(title: 'Account', dim: true),
                  const SizedBox(height: ZapTokens.space8),
                  ZapCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ZapSettingsTile(
                          icon: Icons.settings_outlined,
                          title: 'Settings',
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Zap.toNamed(AppRoutes.settings),
                        ),
                        ZapSettingsTile(
                          icon: Icons.manage_accounts_rounded,
                          title: 'Account & Data',
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Zap.toNamed(AppRoutes.accountData),
                        ),
                        ZapSettingsTile(
                          icon: Icons.privacy_tip_outlined,
                          title: 'Privacy Policy',
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: SupportActions.openPrivacyPolicy,
                        ),
                        ZapSettingsTile(
                          icon: Icons.logout_rounded,
                          title: 'Logout',
                          destructive: true,
                          onTap: () => _logout(context),
                        ),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

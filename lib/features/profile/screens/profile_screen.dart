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
import 'package:zap/features/profile/widgets/sheets/data_storage_sheet.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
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
              sliver: SliverList.list(
                children: [
                  _ProfileHero(
                    name: userName,
                    username: username,
                    imageUrl: user?.photoURL,
                    initials: _initialsFor(userName),
                    onEdit: () => showDialog(
                      context: context,
                      builder: (_) => EditNameDialog(currentName: userName),
                    ),
                    onSettings: () => Zap.toNamed(AppRoutes.settings),
                  ),
                  const SizedBox(height: ZapTokens.space24),
                  _StatsRow(
                    transfers: ctrl.totalFiles.value,
                    friends: ctrl.friendCount,
                    devices: ctrl.deviceCount,
                  ),
                  const SizedBox(height: ZapTokens.space20),
                  _StorageCard(
                    totalBytes: ctrl.totalBytes,
                    totalFiles: ctrl.totalFiles.value,
                  ),
                  const SizedBox(height: ZapTokens.space24),
                  AppSignalBuilder(() {
                    if (!Zap.isRegistered<DeviceService>()) {
                      return const SizedBox.shrink();
                    }
                    final service = Zap.find<DeviceService>();
                    final devices = service.myDevices;
                    if (devices.isEmpty) return const SizedBox.shrink();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ZapSectionHeader(
                          title: 'My Devices',
                          action: 'Add',
                          onAction: () => Zap.toNamed(AppRoutes.showQr),
                        ),
                        const SizedBox(height: ZapTokens.space8),
                        for (final device in devices) ...[
                          _DeviceCard(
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
                      ],
                    );
                  }),
                  const SizedBox(height: ZapTokens.space12),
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
                ],
              ),
            ),
          ],
        ),
      ),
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
}

class _ProfileHero extends StatelessWidget {
  final String name;
  final String username;
  final String? imageUrl;
  final String initials;
  final VoidCallback onEdit;
  final VoidCallback onSettings;

  const _ProfileHero({
    required this.name,
    required this.username,
    required this.imageUrl,
    required this.initials,
    required this.onEdit,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          right: 0,
          top: 0,
          child: ZapIconButton(
            icon: Icons.settings_outlined,
            tooltip: 'Settings',
            onTap: onSettings,
          ),
        ),
        Column(
          children: [
            Center(
              child: ZapAvatar(
                imageUrl: imageUrl,
                initials: initials,
                size: 96,
                statusColor: ZapTokens.signalGreen,
              ),
            ),
            const SizedBox(height: ZapTokens.space16),
            Text(
              name,
              textAlign: TextAlign.center,
              style: ZapTokens.displayLg.copyWith(
                color: ZapTokens.textFor(context),
              ),
            ),
            const SizedBox(height: ZapTokens.space4),
            Text(
              '@$username',
              textAlign: TextAlign.center,
              style: ZapTokens.bodyMd.copyWith(
                color: ZapTokens.mutedTextFor(context),
              ),
            ),
            const SizedBox(height: ZapTokens.space16),
            ZapButton(
              label: 'Edit Profile',
              variant: ZapButtonVariant.ghost,
              size: ZapButtonSize.sm,
              onTap: onEdit,
            ),
          ],
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  final int transfers;
  final int friends;
  final int devices;

  const _StatsRow({
    required this.transfers,
    required this.friends,
    required this.devices,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            value: '$transfers',
            label: 'Transfers',
            color: ZapTokens.signalBlue,
          ),
        ),
        const SizedBox(width: ZapTokens.space12),
        Expanded(
          child: _StatCard(
            value: '$friends',
            label: 'Friends',
            color: ZapTokens.signalPurple,
          ),
        ),
        const SizedBox(width: ZapTokens.space12),
        Expanded(
          child: _StatCard(
            value: '$devices',
            label: 'Devices',
            color: ZapTokens.signalGreen,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatCard({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ZapCard(
      glow: color,
      padding: const EdgeInsets.symmetric(
        horizontal: ZapTokens.space12,
        vertical: ZapTokens.space16,
      ),
      child: Column(
        children: [
          Text(
            value,
            style: ZapTokens.displayLg.copyWith(color: color),
          ),
          const SizedBox(height: ZapTokens.space8),
          Text(
            label.toUpperCase(),
            style: ZapTokens.label.copyWith(
              color: ZapTokens.mutedTextFor(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _StorageCard extends StatelessWidget {
  final int totalBytes;
  final int totalFiles;

  const _StorageCard({
    required this.totalBytes,
    required this.totalFiles,
  });

  @override
  Widget build(BuildContext context) {
    const totalStorage = 128.0 * 1024.0 * 1024.0 * 1024.0;
    final usedStorage = 64.0 * 1024.0 * 1024.0 * 1024.0 + totalBytes;
    final progress = (usedStorage / totalStorage).clamp(0.0, 1.0);
    final freeStorage = totalStorage - usedStorage;
    final signal = progress > 0.9
        ? ZapTokens.signalRose
        : progress > 0.8
            ? ZapTokens.signalAmber
            : ZapTokens.signalBlue;

    return ZapCard(
      glow: progress > 0.8 ? signal : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Storage',
                  style: ZapTokens.titleMd.copyWith(
                    color: ZapTokens.textFor(context),
                  ),
                ),
              ),
              ZapButton(
                label: 'Manage Files',
                variant: ZapButtonVariant.ghost,
                size: ZapButtonSize.sm,
                onTap: () => DataStorageSheet.show(),
              ),
            ],
          ),
          const SizedBox(height: ZapTokens.space12),
          ZapProgressBar(value: progress, color: signal),
          const SizedBox(height: ZapTokens.space12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Used ${FileSizeFormatter.format(usedStorage.toInt())}',
                style: ZapTokens.label.copyWith(
                  color: ZapTokens.mutedTextFor(context),
                ),
              ),
              Text(
                'Free ${FileSizeFormatter.format(freeStorage.toInt())}',
                style: ZapTokens.label.copyWith(
                  color: ZapTokens.mutedTextFor(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: ZapTokens.space12),
          Text(
            'Zap moved ${FileSizeFormatter.format(totalBytes)} across $totalFiles transfers.',
            style: ZapTokens.bodyMd.copyWith(
              color: ZapTokens.mutedTextFor(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  final String name;
  final String os;
  final bool active;
  final VoidCallback onRemove;

  const _DeviceCard({
    required this.name,
    required this.os,
    required this.active,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return ZapCard(
      child: Row(
        children: [
          Icon(_iconFor(os), color: ZapTokens.signalBlue),
          const SizedBox(width: ZapTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: ZapTokens.titleMd.copyWith(
                    color: ZapTokens.textFor(context),
                  ),
                ),
                const SizedBox(height: ZapTokens.space4),
                ZapStatusBadge(
                  status: active ? ZapStatus.success : ZapStatus.pending,
                  label: active ? 'Active now' : 'Offline',
                ),
              ],
            ),
          ),
          ZapIconButton(
            icon: Icons.close_rounded,
            tooltip: 'Remove device',
            onTap: onRemove,
          ),
        ],
      ),
    );
  }

  IconData _iconFor(String os) {
    final normalized = os.toLowerCase();
    if (normalized.contains('android')) return Icons.phone_android_rounded;
    if (normalized.contains('ios')) return Icons.phone_iphone_rounded;
    if (normalized.contains('windows')) return Icons.laptop_windows_rounded;
    if (normalized.contains('mac')) return Icons.laptop_mac_rounded;
    return Icons.devices_rounded;
  }
}

String _initialsFor(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .toList(growable: false);
  if (parts.isEmpty) return 'Z';
  return parts.map((part) => part[0]).join();
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/core/services/discovery/discovery_service.dart';
import 'package:unishare_app/core/widgets/feedback/app_toast.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

class ActionButtonsSection extends StatelessWidget {
  const ActionButtonsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: _ActionCard(
              title: 'Send',
              subtitle: 'Share files fast',
              icon: Icons.arrow_upward_rounded,
              color: const Color(0xFF135BEC),
              onTap: _showSendOptions,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _ActionCard(
              title: 'Receive',
              subtitle: 'Accept incoming',
              icon: Icons.arrow_downward_rounded,
              color: const Color(0xFF00B8A9),
              onTap: _showReceiveOptions,
            ),
          ),
        ],
      ),
    );
  }

  static void _showSendOptions() {
    final controller = Get.find<RemoteShareController>();

    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Get.theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Send Files',
                style: Get.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Pick files first, then choose where to send them.',
                style: Get.textTheme.bodyMedium?.copyWith(
                  color: Get.theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 20),
              _ActionOptionTile(
                icon: Icons.devices_other_rounded,
                title: 'My Devices',
                subtitle: 'Send to another device signed into your account.',
                onTap: () async {
                  Get.back();
                  await controller.pickFiles(replaceSelection: true);
                  if (controller.selectedFiles.isEmpty) return;
                  await controller.showDeviceSelectionDialog();
                },
              ),
              const SizedBox(height: 12),
              _ActionOptionTile(
                icon: Icons.qr_code_scanner_rounded,
                title: 'Scan QR',
                subtitle: 'Scan a device QR code and connect instantly.',
                onTap: () {
                  Get.back();
                  Get.toNamed(AppRoutes.scanQr);
                },
              ),
              const SizedBox(height: 12),
              _ActionOptionTile(
                icon: Icons.people_alt_rounded,
                title: 'Friends',
                subtitle: 'Send to one of your contacts with request approval.',
                onTap: () async {
                  Get.back();
                  await controller.pickFiles(replaceSelection: true);
                  if (controller.selectedFiles.isEmpty) return;
                  await controller.showFriendSelectionDialog();
                },
              ),
              const SizedBox(height: 12),
              _ActionOptionTile(
                icon: Icons.tune_rounded,
                title: 'Advanced Picker',
                subtitle: 'Open the full file selection screen.',
                onTap: () {
                  Get.back();
                  Get.toNamed(AppRoutes.fileSelection);
                },
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  static void _showReceiveOptions() {
    final discovery = Get.find<DiscoveryService>();

    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Get.theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Receive Files',
                style: Get.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose how other devices should send files to this device.',
                style: Get.textTheme.bodyMedium?.copyWith(
                  color: Get.theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 20),
              _ActionOptionTile(
                icon: Icons.qr_code_rounded,
                title: 'Show My QR',
                subtitle: 'Let your own devices scan and connect quickly.',
                onTap: () {
                  Get.back();
                  Get.toNamed(AppRoutes.showQr);
                },
              ),
              const SizedBox(height: 12),
              _ActionOptionTile(
                icon: Icons.wifi_tethering_rounded,
                title: discovery.isDiscoverable.value
                    ? 'Discovery Already On'
                    : 'Open to Everyone',
                subtitle: discovery.isDiscoverable.value
                    ? 'Nearby devices can already find this device.'
                    : 'Make this device discoverable for 15 minutes.',
                onTap: () {
                  Get.back();
                  if (!discovery.isDiscoverable.value) {
                    discovery.enable();
                    AppToast.success(
                      'Receive mode enabled',
                      detail: 'This device is now discoverable for 15 minutes.',
                    );
                  } else {
                    AppToast.info(
                      'Receive mode is already active',
                      detail:
                          'Nearby devices can already discover and send to you.',
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          splashColor: Colors.white.withValues(alpha: 0.12),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 26),
                ),
                const Spacer(),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon,
                    color: Theme.of(context).colorScheme.primary, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.7),
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

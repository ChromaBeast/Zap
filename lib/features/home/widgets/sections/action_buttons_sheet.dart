import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/core/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/core/widgets/feedback/app_toast.dart';
import 'package:unishare_app/features/home/widgets/sections/action_option_tile.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

Future<void> showSendOptionsSheet(RemoteShareController controller) {
  final theme = Get.theme;
  return Get.bottomSheet(
    Container(
      decoration: BoxDecoration(
        color: theme.bottomSheetTheme.backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: theme.dividerColor.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Send Files',
              style: Get.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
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
            ActionOptionTile(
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
            ActionOptionTile(
              icon: Icons.qr_code_scanner_rounded,
              title: 'Scan QR',
              subtitle: 'Pick files, scan a device, then send directly.',
              onTap: () async {
                Get.back();
                await controller.pickFiles(replaceSelection: true);
                if (controller.selectedFiles.isEmpty) return;
                Get.toNamed(AppRoutes.scanQr);
              },
            ),
            const SizedBox(height: 12),
            ActionOptionTile(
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
            ActionOptionTile(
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

Future<void> showReceiveOptionsSheet(OfflineNearbyService discovery) {
  final theme = Get.theme;
  return Get.bottomSheet(
    Container(
      decoration: BoxDecoration(
        color: theme.bottomSheetTheme.backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: theme.dividerColor.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Receive Files',
              style: Get.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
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
            ActionOptionTile(
              icon: Icons.qr_code_rounded,
              title: 'Show My QR',
              subtitle: 'Let your own devices scan and connect quickly.',
              onTap: () {
                Get.back();
                Get.toNamed(AppRoutes.showQr);
              },
            ),
            const SizedBox(height: 12),
            ActionOptionTile(
              icon: Icons.wifi_tethering_rounded,
              title: discovery.isDiscoverable.value
                  ? 'Nearby Receive On'
                  : 'Open to Nearby',
              subtitle: discovery.isDiscoverable.value
                  ? 'Devices on the same local network can already find this device.'
                  : 'Make this device visible offline on the same local network for 15 minutes.',
              onTap: () async {
                Get.back();
                if (!discovery.isDiscoverable.value) {
                  final enabled = await discovery.enable();
                  if (enabled && discovery.isDiscoverable.value) {
                    AppToast.success(
                      'Nearby receive enabled',
                      detail:
                          'This device is visible offline on the same local network for 15 minutes.',
                    );
                  } else {
                    AppToast.info(
                      'Nearby receive unavailable',
                      detail:
                          'Connect devices to the same Wi-Fi or hotspot to receive nearby.',
                    );
                  }
                } else {
                  AppToast.info(
                    'Nearby receive is already active',
                    detail:
                        'Devices on the same Wi-Fi or hotspot can already discover and send to you.',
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

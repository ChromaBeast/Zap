import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/routes/app_routes.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/shared/widgets/feedback/app_toast.dart';
import 'package:unishare_app/features/transfers/shared/widgets/sections/action_option_tile.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';

part 'action_buttons_sheet_recovery.dart';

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
              subtitle:
                  'Pick a file, then send to another device on your account.',
              onTap: () async {
                Get.back();
                final picked = await controller.pickFilesForSend(
                  replaceSelection: true,
                  allowRecentSuggestions: false,
                );
                if (!picked || controller.selectedFiles.isEmpty) return;
                await controller.showDeviceSelectionDialog();
              },
            ),
            const SizedBox(height: 12),
            ActionOptionTile(
              icon: Icons.qr_code_scanner_rounded,
              title: 'Scan QR',
              subtitle:
                  'Scan first, then choose files only after a device is found.',
              onTap: () async {
                Get.back();
                Get.toNamed(AppRoutes.scanQr);
              },
            ),
            const SizedBox(height: 12),
            ActionOptionTile(
              icon: Icons.people_alt_rounded,
              title: 'Friends',
              subtitle: 'Choose a file, then send to one of your contacts.',
              onTap: () async {
                Get.back();
                final picked = await controller.pickFilesForSend(
                  replaceSelection: true,
                  allowRecentSuggestions: false,
                );
                if (!picked || controller.selectedFiles.isEmpty) return;
                await controller.showFriendSelectionDialog();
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
            _NearbyReceiveRecoveryCard(discovery: discovery),
          ],
        ),
      ),
    ),
    isScrollControlled: true,
  );
}

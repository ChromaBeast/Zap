import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/routes/app_routes.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/shared/services/device/device_service.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:unishare_app/features/transfers/shared/widgets/sections/action_buttons_sheet.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';

part 'action_buttons_section_card.dart';
part 'action_buttons_section_chip.dart';

class ActionButtonsSection extends StatelessWidget {
  const ActionButtonsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<RemoteShareController>();
    final offlineNearby = Get.find<OfflineNearbyService>();
    final deviceService = Get.find<DeviceService>();
    final authService = Get.find<AuthService>();
    final targetPrefs = Get.find<SendTargetPreferencesService>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Obx(() {
        final recentDevice = targetPrefs
            .resolveRecents(
              devices: deviceService.myDevices,
              friends: const [],
            )
            .firstWhereOrNull((target) => target.device != null)
            ?.device;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (recentDevice != null) ...[
              _QuickSendStrip(
                deviceName: recentDevice.name,
                onTap: () => controller.pickAndSendToDevice(recentDevice),
              ),
              const SizedBox(height: 14),
            ],
            _ActionCard(
              title: 'Receive',
              subtitle: 'Open this device for incoming transfers.',
              icon: Icons.arrow_downward_rounded,
              color: const Color(0xFF00B8A9),
              onTap: () => showReceiveOptionsSheet(offlineNearby),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _ShortcutChip(
                  icon: Icons.qr_code_scanner_rounded,
                  label: 'Scan QR',
                  onTap: () => Get.toNamed(AppRoutes.scanQr),
                ),
                _ShortcutChip(
                  icon: Icons.people_alt_rounded,
                  label: 'Friends',
                  onTap: () async {
                    final picked = await controller.pickFilesForSend(
                        replaceSelection: true);
                    if (!picked) return;
                    await controller.showFriendSelectionDialog();
                  },
                ),
                _ShortcutChip(
                  icon: Icons.tune_rounded,
                  label: 'Advanced',
                  onTap: () => Get.toNamed(AppRoutes.fileSelection),
                ),
                if (authService.currentUser != null)
                  _ShortcutChip(
                    icon: Icons.more_horiz_rounded,
                    label: 'All Targets',
                    onTap: () => controller.beginUnifiedSendFlow(),
                  ),
              ],
            ),
          ],
        );
      }),
    );
  }
}

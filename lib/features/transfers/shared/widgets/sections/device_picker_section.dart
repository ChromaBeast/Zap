import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/shared/database/database.dart';
import 'package:unishare_app/shared/models/device_model.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/shared/services/device/device_service.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:unishare_app/shared/widgets/feedback/app_loading.dart';
import 'package:unishare_app/shared/widgets/surfaces/section_header.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/transfers/history/controllers/history_controller.dart';
import 'package:unishare_app/features/transfers/shared/widgets/devices/empty_devices_card.dart';
import 'package:unishare_app/features/transfers/shared/widgets/devices/nearby_peer_item.dart';
import 'package:unishare_app/features/transfers/shared/widgets/devices/remote_device_item.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';

part 'device_picker_section_support.dart';

class DevicePickerSection extends StatelessWidget {
  const DevicePickerSection({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Get.find<AuthService>();
    final deviceService = Get.find<DeviceService>();
    final discovery = Get.find<OfflineNearbyService>();
    final remoteCtrl = Get.find<RemoteShareController>();
    final historyCtrl = Get.find<HistoryController>();
    final metadataService = Get.find<TransferHistoryMetadataService>();
    final targetPrefs = Get.find<SendTargetPreferencesService>();

    return Obx(() {
      final devices = _orderedDevices(
        deviceService.myDevices,
        ownerUid: authService.currentUser?.uid,
        targetPrefs: targetPrefs,
      );
      final recentIds = targetPrefs
          .resolveRecents(
            devices: deviceService.myDevices,
            friends: const <Friend>[],
          )
          .where((item) => item.device != null)
          .map((item) => item.device!.id)
          .toSet();
      final lastSentFiles = _lastSentFilesByDevice(
        historyCtrl.history,
        deviceService.myDevices,
        metadataService,
      );

      return SliverMainAxisGroup(
        slivers: [
          const SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Your Devices',
              icon: Icons.devices_other_rounded,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
          SliverToBoxAdapter(
            child: Text(
              'Choose a device first. The picker comes after.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.68),
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          if (deviceService.isLoading && deviceService.myDevices.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: AppLoading(message: 'Syncing your devices...'),
              ),
            )
          else if (devices.isEmpty)
            const SliverToBoxAdapter(child: EmptyDevicesCard())
          else
            SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 232,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final device = devices[index];
                  final lastFile = lastSentFiles[device.id];
                  return RemoteDeviceItem(
                    device: device,
                    isRecent: recentIds.contains(device.id),
                    lastSharedFileName: lastFile?.fileName,
                    onSend: () => remoteCtrl.pickAndSendToDevice(device),
                    onResendLast: lastFile?.canResend == true
                        ? () => remoteCtrl.resendRecentFileToDevice(
                              device,
                              filePath: lastFile!.filePath!,
                              fileName: lastFile.fileName,
                              fileSize: lastFile.fileSize,
                            )
                        : null,
                  );
                },
                childCount: devices.length,
              ),
            ),
          if (discovery.nearbyPeers.isNotEmpty) ...[
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
            const SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Nearby Offline',
                icon: Icons.wifi_tethering_rounded,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index.isOdd) return const SizedBox(height: 12);
                  final peer = discovery.nearbyPeers[index ~/ 2];
                  return NearbyPeerItem(
                    peer: peer,
                    onSend: () =>
                        remoteCtrl.sendSelectedFilesToNearbyPeer(peer),
                  );
                },
                childCount: math.max(0, discovery.nearbyPeers.length * 2 - 1),
              ),
            ),
          ],
        ],
      );
    });
  }
}

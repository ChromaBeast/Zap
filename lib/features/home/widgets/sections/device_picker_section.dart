import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:unishare_app/core/widgets/feedback/app_loading.dart';
import 'package:unishare_app/core/widgets/surfaces/section_header.dart';
import 'package:unishare_app/core/services/device/device_service.dart';
import 'package:unishare_app/core/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/core/services/sharing/targets/send_target_preferences_service.dart';
import 'package:unishare_app/core/models/device_model.dart';
import 'package:unishare_app/core/database/database.dart';
import 'package:unishare_app/features/home/widgets/devices/remote_device_item.dart';
import 'package:unishare_app/features/home/widgets/devices/empty_devices_card.dart';
import 'package:unishare_app/features/home/widgets/devices/nearby_peer_item.dart';
import 'package:unishare_app/features/home/widgets/devices/quick_share_card.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/history/controllers/history_controller.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

/// Unified device picker — shows "My Devices" and, when any nearby peers are
/// open for discovery, a "Nearby" section underneath.
class DevicePickerSection extends StatelessWidget {
  const DevicePickerSection({super.key});

  @override
  Widget build(BuildContext context) {
    final deviceService = Get.find<DeviceService>();
    final discovery = Get.find<OfflineNearbyService>();
    final remoteCtrl = Get.find<RemoteShareController>();
    final historyCtrl = Get.find<HistoryController>();
    final targetPrefs = Get.find<SendTargetPreferencesService>();

    return Obx(() {
      final recent = _recentDevices(
        historyCtrl.history,
        deviceService.myDevices,
        targetPrefs: targetPrefs,
      );
      return SliverMainAxisGroup(
        slivers: [
          if (recent.isNotEmpty) ...[
            const SliverToBoxAdapter(
              child: SectionHeader(title: 'Quick Share', icon: Icons.bolt),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 168,
                child: ListView.separated(
                  padding: const EdgeInsets.only(right: 4),
                  scrollDirection: Axis.horizontal,
                  itemCount: recent.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final device = recent[index];
                    return QuickShareCard(
                      device: device,
                      onSend: () => _pickAndSend(device, remoteCtrl),
                    );
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
          // ── My Devices section ──────────────────────────────────
          const SliverToBoxAdapter(
            child: SectionHeader(
                title: 'My Devices', icon: Icons.devices_other_rounded),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          if (deviceService.isLoading && deviceService.myDevices.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: AppLoading(message: 'Syncing your devices...'),
              ),
            )
          else if (deviceService.myDevices.isEmpty)
            const SliverToBoxAdapter(child: EmptyDevicesCard())
          else
            SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 188,
              ),
              delegate: SliverChildBuilderDelegate(
                (ctx, i) {
                  final device = deviceService.myDevices[i];
                  return RemoteDeviceItem(
                    device: device,
                    onSend: () => _pickAndSend(device, remoteCtrl),
                  );
                },
                childCount: deviceService.myDevices.length,
              ),
            ),

          // ── Nearby section (only when peers exist) ──────────────
          if (discovery.nearbyPeers.isNotEmpty) ...[
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
            const SliverToBoxAdapter(
              child: SectionHeader(
                  title: 'Nearby Offline', icon: Icons.wifi_tethering_rounded),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) {
                  if (i.isOdd) return const SizedBox(height: 12);
                  final peer = discovery.nearbyPeers[i ~/ 2];
                  return NearbyPeerItem(
                    peer: peer,
                    onSend: () => _pickAndSendPeer(peer, remoteCtrl),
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

  Future<void> _pickAndSend(
      DeviceModel device, RemoteShareController ctrl) async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result == null) return;
    ctrl.replaceSelectedPlatformFiles(result.files);
    await ctrl.sendFilesToDeviceAndRemember(device);
  }

  Future<void> _pickAndSendPeer(
      OfflineNearbyPeer peer, RemoteShareController ctrl) async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result == null) return;
    ctrl.replaceSelectedPlatformFiles(result.files);
    await ctrl.sendSelectedFilesToNearbyPeer(peer);
  }
}

List<DeviceModel> _recentDevices(
    List<TransferHistoryTableData> history, List<DeviceModel> devices,
    {SendTargetPreferencesService? targetPrefs}) {
  if (devices.isEmpty) return [];
  if (targetPrefs != null) {
    final recent = targetPrefs.resolveRecents(
      devices: devices,
      friends: const <Friend>[],
    );
    final recentDevices = recent
        .where((item) => item.device != null)
        .map((item) => item.device!)
        .take(3)
        .toList(growable: false);
    if (recentDevices.isNotEmpty) {
      return recentDevices;
    }
  }
  if (history.isEmpty) return [];
  final seen = <String>{};
  final results = <DeviceModel>[];

  for (final entry in history) {
    if (!entry.isSender) continue;
    final name = entry.userOrDeviceName.trim();
    if (name.isEmpty) continue;
    final key = name.toLowerCase();
    if (seen.contains(key)) continue;
    seen.add(key);

    DeviceModel? match;
    for (final device in devices) {
      if (device.name.toLowerCase() == key) {
        match = device;
        break;
      }
    }

    if (match != null) {
      results.add(match);
      if (results.length == 3) break;
    }
  }

  return results;
}

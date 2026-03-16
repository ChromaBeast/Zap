import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:unishare_app/core/widgets/app_loading.dart';
import 'package:unishare_app/core/widgets/section_header.dart';
import 'package:unishare_app/core/services/device/device_service.dart';
import 'package:unishare_app/core/services/discovery/discovery_service.dart';
import 'package:unishare_app/core/models/device_model.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/home/widgets/remote_device_item.dart';
import 'package:unishare_app/features/home/widgets/empty_devices_card.dart';
import 'package:unishare_app/features/home/widgets/nearby_peer_item.dart';

/// Unified device picker — shows "My Devices" and, when any nearby peers are
/// open for discovery, a "Nearby" section underneath.
class DevicePickerSection extends StatelessWidget {
  const DevicePickerSection({super.key});

  @override
  Widget build(BuildContext context) {
    final deviceService = Get.find<DeviceService>();
    final discovery = Get.find<DiscoveryService>();
    final localCtrl = Get.find<LocalShareController>();

    return Obx(() => SliverMainAxisGroup(
          slivers: [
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
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) {
                    if (i.isOdd) return const SizedBox(height: 12);
                    final device = deviceService.myDevices[i ~/ 2];
                    return RemoteDeviceItem(
                      device: device,
                      onSend: () => _pickAndSend(device, localCtrl),
                    );
                  },
                  childCount: math.max(0, deviceService.myDevices.length * 2 - 1),
                ),
              ),

            // ── Nearby section (only when peers exist) ──────────────
            if (discovery.nearbyPeers.isNotEmpty) ...[
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              const SliverToBoxAdapter(
                child: SectionHeader(
                    title: 'Nearby', icon: Icons.wifi_tethering_rounded),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) {
                    if (i.isOdd) return const SizedBox(height: 12);
                    final peer = discovery.nearbyPeers[i ~/ 2];
                    return NearbyPeerItem(
                      peer: peer,
                      onSend: () => _pickAndSendPeer(peer, localCtrl),
                    );
                  },
                  childCount: math.max(0, discovery.nearbyPeers.length * 2 - 1),
                ),
              ),
            ],
          ],
        ));
  }

  Future<void> _pickAndSend(
      DeviceModel device, LocalShareController ctrl) async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result == null) return;
    for (final f in result.files) {
      await ctrl.sendToDevice(f, device);
    }
  }

  Future<void> _pickAndSendPeer(
      DiscoveryPeer peer, LocalShareController ctrl) async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result == null) return;

    final stub = DeviceModel(
      id: peer.deviceId,
      name: peer.displayName,
      os: 'unknown',
      isOnline: true,
      lastSeen: DateTime.now(),
    );
    for (final f in result.files) {
      await ctrl.sendToDevice(f, stub);
    }
  }
}


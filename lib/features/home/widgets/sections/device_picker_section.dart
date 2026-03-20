import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:unishare_app/core/widgets/feedback/app_loading.dart';
import 'package:unishare_app/core/widgets/surfaces/section_header.dart';
import 'package:unishare_app/core/widgets/surfaces/app_card.dart';
import 'package:unishare_app/core/utils/platform_file_dedupe.dart';
import 'package:unishare_app/core/services/device/device_service.dart';
import 'package:unishare_app/core/services/discovery/discovery_service.dart';
import 'package:unishare_app/core/models/device_model.dart';
import 'package:unishare_app/core/database/database.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/home/widgets/devices/remote_device_item.dart';
import 'package:unishare_app/features/home/widgets/devices/empty_devices_card.dart';
import 'package:unishare_app/features/home/widgets/devices/nearby_peer_item.dart';
import 'package:unishare_app/features/history/controllers/history_controller.dart';

/// Unified device picker — shows "My Devices" and, when any nearby peers are
/// open for discovery, a "Nearby" section underneath.
class DevicePickerSection extends StatelessWidget {
  const DevicePickerSection({super.key});

  @override
  Widget build(BuildContext context) {
    final deviceService = Get.find<DeviceService>();
    final discovery = Get.find<DiscoveryService>();
    final localCtrl = Get.find<LocalShareController>();
    final historyCtrl = Get.find<HistoryController>();

    return Obx(() {
      final recent =
          _recentDevices(historyCtrl.history, deviceService.myDevices);
      return SliverMainAxisGroup(
        slivers: [
          if (recent.isNotEmpty) ...[
            const SliverToBoxAdapter(
              child: SectionHeader(title: 'Quick Share', icon: Icons.bolt),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 110,
                child: ListView.separated(
                  padding: const EdgeInsets.only(right: 4),
                  scrollDirection: Axis.horizontal,
                  itemCount: recent.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final device = recent[index];
                    return _QuickShareCard(
                      device: device,
                      onSend: () => _pickAndSend(device, localCtrl),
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
      );
    });
  }

  Future<void> _pickAndSend(
      DeviceModel device, LocalShareController ctrl) async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result == null) return;
    for (final f in uniquePlatformFiles(result.files)) {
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
    for (final f in uniquePlatformFiles(result.files)) {
      await ctrl.sendToDevice(f, stub);
    }
  }
}

List<DeviceModel> _recentDevices(
  List<TransferHistoryTableData> history,
  List<DeviceModel> devices,
) {
  if (history.isEmpty || devices.isEmpty) return [];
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

class _QuickShareCard extends StatelessWidget {
  final DeviceModel device;
  final VoidCallback onSend;

  const _QuickShareCard({
    required this.device,
    required this.onSend,
  });

  IconData get _icon {
    switch (device.os.toLowerCase()) {
      case 'android':
        return Icons.android;
      case 'ios':
        return Icons.phone_iphone;
      case 'windows':
        return Icons.window;
      case 'macos':
        return Icons.laptop_mac;
      default:
        return Icons.devices;
    }
  }

  Color _platformColor(BuildContext context) {
    switch (device.os.toLowerCase()) {
      case 'android':
        return const Color(0xFF3DDC84);
      case 'ios':
        return const Color(0xFF007AFF);
      case 'windows':
        return const Color(0xFF00BCF2);
      case 'macos':
        return const Color(0xFF888888);
      default:
        return AppTheme.primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final secondaryText =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5);
    final accentColor =
        device.isOnline ? _platformColor(context) : secondaryText;

    return SizedBox(
      width: 160,
      child: AppCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_icon, color: accentColor, size: 20),
                ),
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: device.isOnline
                          ? Colors.green
                          : Theme.of(context).dividerColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Theme.of(context).cardColor,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              device.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 28,
              child: TextButton(
                onPressed: onSend,
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryColor,
                  backgroundColor:
                      AppTheme.primaryColor.withValues(alpha: 0.09),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Send',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

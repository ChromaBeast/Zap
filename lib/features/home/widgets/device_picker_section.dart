import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:unishare_app/core/widgets/app_loading.dart';
import 'package:unishare_app/core/widgets/section_header.dart';
import 'package:unishare_app/core/services/device_service.dart';
import 'package:unishare_app/core/services/discovery_service.dart';
import 'package:unishare_app/core/models/device_model.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/widgets/app_card.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/home/widgets/remote_device_item.dart';

/// Unified device picker — shows "My Devices" and, when any nearby peers are
/// open for discovery, a "Nearby" section underneath.
///
/// Sending to a nearby peer reuses [LocalShareController.sendToDevice] via a
/// lightweight [DeviceModel] stub built from the [DiscoveryPeer].
class DevicePickerSection extends StatelessWidget {
  const DevicePickerSection({super.key});

  @override
  Widget build(BuildContext context) {
    final deviceService = Get.find<DeviceService>();
    final discovery = Get.find<DiscoveryService>();
    final localCtrl = Get.find<LocalShareController>();

    return Obx(() => _buildSlivers(context, deviceService, discovery, localCtrl));
  }

  Widget _buildSlivers(
    BuildContext context,
    DeviceService deviceService,
    DiscoveryService discovery,
    LocalShareController localCtrl,
  ) {
    final myDevices = deviceService.myDevices;
    final nearbyPeers = discovery.nearbyPeers;

    return SliverMainAxisGroup(
      slivers: [
        // ── My Devices section ──────────────────────────────────
        SliverToBoxAdapter(
          child: SectionHeader(
              title: 'My Devices', icon: Icons.devices_other_rounded),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        if (deviceService.isLoading && myDevices.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: AppLoading(message: 'Syncing your devices...'),
            ),
          )
        else if (myDevices.isEmpty)
          SliverToBoxAdapter(child: _EmptyDevicesCard(context: context))
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (ctx, i) {
                if (i.isOdd) return const SizedBox(height: 12);
                final device = myDevices[i ~/ 2];
                return RemoteDeviceItem(
                  device: device,
                  onSend: () => _pickAndSend(device, localCtrl),
                );
              },
              childCount: math.max(0, myDevices.length * 2 - 1),
            ),
          ),

        // ── Nearby section (only when peers exist) ──────────────
        if (nearbyPeers.isNotEmpty) ...[
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
          SliverToBoxAdapter(
            child: SectionHeader(
                title: 'Nearby', icon: Icons.wifi_tethering_rounded),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (ctx, i) {
                if (i.isOdd) return const SizedBox(height: 12);
                final peer = nearbyPeers[i ~/ 2];
                return _NearbyPeerItem(
                  peer: peer,
                  onSend: () => _pickAndSendPeer(peer, localCtrl),
                );
              },
              childCount: math.max(0, nearbyPeers.length * 2 - 1),
            ),
          ),
        ],
      ],
    );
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
    // Build a minimal DeviceModel stub — only id and name are needed for
    // WebRTC signaling (startConnection uses deviceId as the signaling key).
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

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyDevicesCard extends StatelessWidget {
  final BuildContext context;
  const _EmptyDevicesCard({required this.context});

  @override
  Widget build(BuildContext ctx) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(Icons.devices, size: 48,
              color: Theme.of(ctx).dividerColor),
          const SizedBox(height: 16),
          Text(
            'No other devices logged in.\n'
            'Log in on another device or switch to Everyone mode to share nearby.',
            style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(ctx).disabledColor,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ── Nearby peer tile ──────────────────────────────────────────────────────────

class _NearbyPeerItem extends StatelessWidget {
  final DiscoveryPeer peer;
  final VoidCallback onSend;

  const _NearbyPeerItem({required this.peer, required this.onSend});

  @override
  Widget build(BuildContext context) {
    final remaining = peer.expiresAt.difference(DateTime.now());
    final mins = remaining.inMinutes;
    final expiryLabel = mins > 0 ? '$mins min left' : 'Expiring soon';

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.person_rounded,
                color: AppTheme.primaryColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  peer.displayName,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Open · $expiryLabel',
                      style: const TextStyle(
                        color: Colors.green,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onSend,
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.primaryColor,
              backgroundColor:
                  AppTheme.primaryColor.withValues(alpha: 0.09),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Send',
                style:
                    TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/app_runtime.dart';
import '../models/radar_filter.dart';

class RadarScreenList extends StatelessWidget {
  final String query;
  final RadarFilter selectedFilter;
  final String? selectedDeviceId;
  final bool isScanning;
  final ValueChanged<String> onDeviceSelected;

  const RadarScreenList({
    super.key,
    required this.query,
    required this.selectedFilter,
    required this.selectedDeviceId,
    required this.isScanning,
    required this.onDeviceSelected,
  });

  @override
  Widget build(BuildContext context) {
    final authService = Zap.find<AuthService>();
    final friendsService = Zap.find<FriendsService>();
    final deviceService = Zap.find<DeviceService>();
    final discovery = Zap.find<OfflineNearbyService>();
    final nativeDiscovery = Zap.find<NearbyNativeTransportService>();
    final remoteShare = Zap.find<RemoteShareWorkflow>();

    final myUid = authService.currentUser?.uid;
    final devices = deviceService.myDevices;
    final friends = friendsService.friends;
    final deviceIds = devices.map((d) => d.id).toSet();

    final mergedPeers = <String, LocalNearbyPeer>{};
    for (final peer in discovery.nearbyPeers) {
      mergedPeers['${peer.uid}::${peer.deviceId}'] = peer;
    }
    for (final peer in nativeDiscovery.nearbyPeers) {
      mergedPeers['${peer.uid}::${peer.deviceId}'] = peer;
    }
    final peers = mergedPeers.values
        .where((p) => !(p.uid == myUid && deviceIds.contains(p.deviceId)))
        .toList(growable: false);

    final q = query.toLowerCase();
    final filteredDevices = _filterDevices(devices, q);
    final filteredFriends = _filterFriends(friends, q);
    final filteredGuests = _filterGuests(peers, q);
    final isEmpty =
        filteredDevices.isEmpty && filteredFriends.isEmpty && filteredGuests.isEmpty;

    return AnimatedSwitcher(
      duration: ZapMotion.normal,
      child: isEmpty
          ? ZapEmptyState(
              icon: ZapRadarPulse(active: isScanning, ringCount: 3, size: 64),
              title: 'Scanning...',
              subtitle: 'Make sure nearby devices have Zap open',
            )
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20),
              children: [
                ..._deviceSection(filteredDevices, remoteShare),
                ..._friendSection(filteredFriends, remoteShare),
                ..._guestSection(filteredGuests, remoteShare),
              ],
            ),
    );
  }

  List<DeviceModel> _filterDevices(List<DeviceModel> all, String q) {
    if (selectedFilter != RadarFilter.all && selectedFilter != RadarFilter.devices) return [];
    return all.where((d) => d.name.toLowerCase().contains(q)).toList();
  }

  List<dynamic> _filterFriends(List<dynamic> all, String q) {
    if (selectedFilter != RadarFilter.all && selectedFilter != RadarFilter.people) return [];
    return all.where((f) => f.friendDisplayName.toLowerCase().contains(q)).toList();
  }

  List<LocalNearbyPeer> _filterGuests(List<LocalNearbyPeer> all, String q) {
    if (selectedFilter != RadarFilter.all && selectedFilter != RadarFilter.guests) return [];
    return all.where((p) => p.displayName.toLowerCase().contains(q)).toList();
  }

  List<Widget> _deviceSection(List<DeviceModel> devices, RemoteShareWorkflow share) {
    if (devices.isEmpty) return [];
    return [
      ZapSectionHeader(title: 'Devices (${devices.length})', dim: true),
      const SizedBox(height: ZapTokens.space8),
      ...devices.map((d) => Padding(
            padding: const EdgeInsets.only(bottom: ZapTokens.space8),
            child: ZapDeviceTile(
              name: d.name,
              os: d.os,
              selected: selectedDeviceId == d.id,
              onTap: () => onDeviceSelected(d.id),
              onSend: () => share.pickAndSendToDevice(d),
            ),
          )),
      const SizedBox(height: ZapTokens.space16),
    ];
  }

  List<Widget> _friendSection(List<dynamic> friends, RemoteShareWorkflow share) {
    if (friends.isEmpty) return [];
    return [
      ZapSectionHeader(title: 'Friends (${friends.length})', dim: true),
      const SizedBox(height: ZapTokens.space8),
      ...friends.map((f) => Padding(
            padding: const EdgeInsets.only(bottom: ZapTokens.space8),
            child: ZapFriendTile(
              name: f.friendDisplayName.isNotEmpty
                  ? f.friendDisplayName
                  : f.friendEmail.split('@').first,
              subtitle: f.friendEmail,
              isOnline: f.isOnline.value,
              onSend: () async {
                final picked = await share.pickFilesForSend(replaceSelection: true);
                if (picked) await share.sendFilesToFriendAndRemember(f);
              },
            ),
          )),
      const SizedBox(height: ZapTokens.space16),
    ];
  }

  List<Widget> _guestSection(List<LocalNearbyPeer> guests, RemoteShareWorkflow share) {
    if (guests.isEmpty) return [];
    return [
      ZapSectionHeader(title: 'Guests (${guests.length})', dim: true),
      const SizedBox(height: ZapTokens.space8),
      ...guests.map((p) => Padding(
            padding: const EdgeInsets.only(bottom: ZapTokens.space8),
            child: ZapDeviceTile(
              name: p.displayName,
              os: p.displayName.toLowerCase().contains('mac') ||
                      p.displayName.toLowerCase().contains('windows')
                  ? 'Desktop'
                  : 'Android',
              onSend: () => share.sendSelectedFilesToNearbyPeer(p),
            ),
          )),
      const SizedBox(height: ZapTokens.space16),
    ];
  }
}

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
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

enum RadarFilter { all, devices, people, guests }

class RadarScreen extends StatefulWidget {
  const RadarScreen({super.key});

  @override
  State<RadarScreen> createState() => _RadarScreenState();
}

class _RadarScreenState extends State<RadarScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _refreshController;
  RadarFilter _selectedFilter = RadarFilter.all;
  String _query = '';
  String? _selectedDeviceId;
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _refreshController = AnimationController(
      vsync: this,
      duration: ZapMotion.glacial,
    );
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  void _triggerRefresh() {
    if (_refreshController.isAnimating) return;
    setState(() => _isScanning = true);
    _refreshController.forward(from: 0).then((_) {
      if (mounted) setState(() => _isScanning = false);
    });
    final discovery = Zap.find<OfflineNearbyService>();
    discovery.startWatchingNearby();
  }

  @override
  Widget build(BuildContext context) {
    final authService = Zap.find<AuthService>();
    final friendsService = Zap.find<FriendsService>();
    final deviceService = Zap.find<DeviceService>();
    final discovery = Zap.find<OfflineNearbyService>();
    final nativeDiscovery = Zap.find<NearbyNativeTransportService>();
    final remoteShare = Zap.find<RemoteShareWorkflow>();

    return AppSignalBuilder(() {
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
          .where((peer) => !(peer.uid == myUid && deviceIds.contains(peer.deviceId)))
          .toList(growable: false);

      final filteredDevices = _selectedFilter == RadarFilter.all || _selectedFilter == RadarFilter.devices
          ? devices.where((d) => d.name.toLowerCase().contains(_query.toLowerCase())).toList()
          : <DeviceModel>[];

      final filteredFriends = _selectedFilter == RadarFilter.all || _selectedFilter == RadarFilter.people
          ? friends.where((f) => f.friendDisplayName.toLowerCase().contains(_query.toLowerCase())).toList()
          : [];

      final filteredGuests = _selectedFilter == RadarFilter.all || _selectedFilter == RadarFilter.guests
          ? peers.where((p) => p.displayName.toLowerCase().contains(_query.toLowerCase())).toList()
          : <LocalNearbyPeer>[];

      final isEmpty = filteredDevices.isEmpty && filteredFriends.isEmpty && filteredGuests.isEmpty;

      return ZapScaffold(
        ambient: AmbientMode.pulse,
        ambientColor: ZapTokens.signalBlue,
        padding: EdgeInsets.zero,
        safeArea: false,
        appBar: ZapAppBar(
          titleText: 'Radar',
          blur: true,
          actions: [
            RotationTransition(
              turns: _refreshController,
              child: ZapIconButton(
                icon: LucideIcons.refreshCw,
                onTap: _triggerRefresh,
              ),
            ),
            const SizedBox(width: ZapTokens.space12),
          ],
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20, vertical: ZapTokens.space8),
                child: ZapSearchBar(
                  hint: 'Filter by name...',
                  onChanged: (val) => setState(() => _query = val),
                ),
              ),
              const SizedBox(height: ZapTokens.space8),
              _buildFilterChips(),
              const SizedBox(height: ZapTokens.space16),
              Expanded(
                child: AnimatedSwitcher(
                  duration: ZapMotion.normal,
                  child: isEmpty
                      ? ZapEmptyState(
                          icon: ZapRadarPulse(active: _isScanning, ringCount: 3, size: 64),
                          title: 'Scanning...',
                          subtitle: 'Make sure nearby devices have Zap open',
                        )
                      : ListView(
                          padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20),
                          children: [
                            if (filteredDevices.isNotEmpty) ...[
                              ZapSectionHeader(title: 'Devices (${filteredDevices.length})', dim: true),
                              const SizedBox(height: ZapTokens.space8),
                              ...filteredDevices.map((d) => Padding(
                                    padding: const EdgeInsets.only(bottom: ZapTokens.space8),
                                    child: ZapDeviceTile(
                                      name: d.name,
                                      os: d.os,
                                      selected: _selectedDeviceId == d.id,
                                      onTap: () => setState(() => _selectedDeviceId = d.id),
                                      onSend: () => remoteShare.pickAndSendToDevice(d),
                                    ),
                                  )),
                              const SizedBox(height: ZapTokens.space16),
                            ],
                            if (filteredFriends.isNotEmpty) ...[
                              ZapSectionHeader(title: 'Friends (${filteredFriends.length})', dim: true),
                              const SizedBox(height: ZapTokens.space8),
                              ...filteredFriends.map((f) => Padding(
                                    padding: const EdgeInsets.only(bottom: ZapTokens.space8),
                                    child: ZapFriendTile(
                                      name: f.friendDisplayName.isNotEmpty ? f.friendDisplayName : f.friendEmail.split('@').first,
                                      subtitle: f.friendEmail,
                                      isOnline: f.isOnline.value,
                                      onSend: () async {
                                        final picked = await remoteShare.pickFilesForSend(replaceSelection: true);
                                        if (picked) {
                                          await remoteShare.sendFilesToFriendAndRemember(f);
                                        }
                                      },
                                    ),
                                  )),
                              const SizedBox(height: ZapTokens.space16),
                            ],
                            if (filteredGuests.isNotEmpty) ...[
                              ZapSectionHeader(title: 'Guests (${filteredGuests.length})', dim: true),
                              const SizedBox(height: ZapTokens.space8),
                              ...filteredGuests.map((p) => Padding(
                                    padding: const EdgeInsets.only(bottom: ZapTokens.space8),
                                    child: ZapDeviceTile(
                                      name: p.displayName,
                                      os: p.displayName.toLowerCase().contains('mac') || p.displayName.toLowerCase().contains('windows') ? 'Desktop' : 'Android',
                                      onSend: () => remoteShare.sendSelectedFilesToNearbyPeer(p),
                                    ),
                                  )),
                              const SizedBox(height: ZapTokens.space16),
                            ],
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20),
      child: Row(
        children: RadarFilter.values.map((filter) {
          final label = filter.name[0].toUpperCase() + filter.name.substring(1);
          return Padding(
            key: ValueKey(filter),
            padding: const EdgeInsets.only(right: ZapTokens.space8),
            child: ZapChip(
              label: label,
              isSelected: _selectedFilter == filter,
              onTap: () => setState(() => _selectedFilter = filter),
            ),
          );
        }).toList(),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/friends/widgets/tabs/friends_tab.dart';
import 'package:zap/features/friends/widgets/tabs/requests_tab.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/app_runtime.dart';

enum RadarFilterSegment { all, myDevices, people, guests }

class RadarScreen extends StatefulWidget {
  const RadarScreen({super.key});

  @override
  State<RadarScreen> createState() => _RadarScreenState();
}

class _RadarScreenState extends State<RadarScreen> {
  String _query = '';
  RadarFilterSegment _segment = RadarFilterSegment.all;

  @override
  Widget build(BuildContext context) {
    final authService = Zap.find<AuthService>();
    final friendsService = Zap.find<FriendsService>();
    final deviceService = Zap.find<DeviceService>();
    final discovery = Zap.find<OfflineNearbyService>();
    final nativeDiscovery = Zap.find<NearbyNativeTransportService>();
    final remoteShare = Zap.find<RemoteShareWorkflow>();
    final friendsController = Zap.find<FriendsFeatureState>();

    return AppSignalBuilder(() {
      final incomingCount = friendsController.incomingRequests.length;
      final myUid = authService.currentUser?.uid;

      return DefaultTabController(
        length: 3,
        child: ZapScaffold(
          ambient: AmbientMode.pulse,
          ambientColor: ZapTokens.signalBlue,
          padding: EdgeInsets.zero,
          safeArea: false,
          appBar: ZapAppBar(
            titleText: 'Nearby',
            actions: [
              if (incomingCount > 0)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(right: ZapTokens.space8),
                    child: ZapStatusBadge(
                      status: ZapStatus.pending,
                      label: '$incomingCount requests',
                    ),
                  ),
                ),
              ZapIconButton(
                icon: LucideIcons.userPlus,
                tooltip: 'Add friend',
                onTap: () => Zap.toNamed(AppRoutes.addFriend),
              ),
              const SizedBox(width: ZapTokens.space8),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => Zap.toNamed(AppRoutes.addFriend),
            backgroundColor: ZapTokens.signalBlue,
            foregroundColor: Colors.white,
            child: const Icon(LucideIcons.plus),
          ),
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(
                    ZapTokens.space16,
                    ZapTokens.space8,
                    ZapTokens.space16,
                    ZapTokens.space12,
                  ),
                  child: ZapTabBar(tabs: ['Nearby', 'Friends', 'Requests']),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildNearbyTab(
                        authService: authService,
                        friendsService: friendsService,
                        deviceService: deviceService,
                        discovery: discovery,
                        nativeDiscovery: nativeDiscovery,
                        remoteShare: remoteShare,
                        myUid: myUid,
                      ),
                      FriendsTab(controller: friendsController),
                      RequestsTab(controller: friendsController),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildNearbyTab({
    required AuthService authService,
    required FriendsService friendsService,
    required DeviceService deviceService,
    required OfflineNearbyService discovery,
    required NearbyNativeTransportService nativeDiscovery,
    required RemoteShareWorkflow remoteShare,
    required String? myUid,
  }) {
    final deviceById = {
      for (final device in deviceService.myDevices) device.id: device,
    };
    final friendByUid = {
      for (final friend in friendsService.friends) friend.friendUserId: friend,
    };

    final mergedPeers = <String, LocalNearbyPeer>{};
    for (final peer in discovery.nearbyPeers) {
      mergedPeers['${peer.uid}::${peer.deviceId}'] = peer;
    }
    for (final peer in nativeDiscovery.nearbyPeers) {
      mergedPeers['${peer.uid}::${peer.deviceId}'] = peer;
    }

    final nearbyDevices = <_RadarTarget>[];
    final nearbyContacts = <_RadarTarget>[];
    final nearbyGuests = <_RadarTarget>[];

    for (final peer in mergedPeers.values) {
      final matchedDevice =
          peer.uid == myUid ? deviceById[peer.deviceId] : null;
      final matchedFriend = friendByUid[peer.uid];
      if (matchedDevice != null) {
        nearbyDevices.add(
          _RadarTarget(
            kind: RadarFilterSegment.myDevices,
            label: matchedDevice.name,
            subtitle: 'My device',
            peer: peer,
            device: matchedDevice,
          ),
        );
        continue;
      }
      if (matchedFriend != null) {
        final name = matchedFriend.friendDisplayName.isNotEmpty
            ? matchedFriend.friendDisplayName
            : matchedFriend.friendEmail.split('@').first;
        nearbyContacts.add(
          _RadarTarget(
            kind: RadarFilterSegment.people,
            label: name,
            subtitle: 'Friend nearby',
            peer: peer,
            friend: matchedFriend,
          ),
        );
        continue;
      }
      nearbyGuests.add(
        _RadarTarget(
          kind: RadarFilterSegment.guests,
          label: peer.displayName,
          subtitle: 'Guest device',
          peer: peer,
        ),
      );
    }

    final filteredDevices = _applyFilters(nearbyDevices);
    final filteredContacts = _applyFilters(nearbyContacts);
    final filteredGuests = _applyFilters(nearbyGuests);
    final totalCount = filteredDevices.length +
        filteredContacts.length +
        filteredGuests.length;
    final showEmpty = totalCount == 0;

    return RefreshIndicator(
      onRefresh: () async {
        discovery.startWatchingNearby();
        await Future<void>.delayed(const Duration(milliseconds: 800));
      },
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                ZapTokens.space16,
                ZapTokens.space8,
                ZapTokens.space16,
                ZapTokens.space16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _RadarHero(count: totalCount),
                  const SizedBox(height: ZapTokens.space16),
                  ZapSearchBar(
                    hint: 'Filter by name or device',
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  const SizedBox(height: ZapTokens.space12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(
                          label: 'All',
                          selected: _segment == RadarFilterSegment.all,
                          onTap: () =>
                              setState(() => _segment = RadarFilterSegment.all),
                        ),
                        _FilterChip(
                          label: 'My Devices',
                          selected: _segment == RadarFilterSegment.myDevices,
                          onTap: () => setState(
                            () => _segment = RadarFilterSegment.myDevices,
                          ),
                        ),
                        _FilterChip(
                          label: 'People',
                          selected: _segment == RadarFilterSegment.people,
                          onTap: () => setState(
                            () => _segment = RadarFilterSegment.people,
                          ),
                        ),
                        _FilterChip(
                          label: 'Guests',
                          selected: _segment == RadarFilterSegment.guests,
                          onTap: () => setState(
                            () => _segment = RadarFilterSegment.guests,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (showEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: ZapEmptyState(
                iconData: LucideIcons.radar,
                headline: 'No Devices Found',
                subtext:
                    'Keep Zap open nearby and make sure discovery is active.',
              ),
            )
          else ...[
            if (filteredDevices.isNotEmpty &&
                _showsSegment(RadarFilterSegment.myDevices))
              _buildSliverSection(
                'My Devices Nearby',
                filteredDevices,
                (target) => remoteShare.pickAndSendToDevice(target.device!),
              ),
            if (filteredContacts.isNotEmpty &&
                _showsSegment(RadarFilterSegment.people))
              _buildSliverSection(
                'People Nearby',
                filteredContacts,
                (target) => remoteShare.sendSelectedFilesToNearbyPeer(
                  target.peer,
                ),
              ),
            if (filteredGuests.isNotEmpty &&
                _showsSegment(RadarFilterSegment.guests))
              _buildSliverSection(
                'Guests Nearby',
                filteredGuests,
                (target) => remoteShare.sendSelectedFilesToNearbyPeer(
                  target.peer,
                ),
              ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: ZapTokens.space40)),
        ],
      ),
    );
  }

  bool _showsSegment(RadarFilterSegment segment) =>
      _segment == RadarFilterSegment.all || _segment == segment;

  List<_RadarTarget> _applyFilters(List<_RadarTarget> targets) {
    return targets.where((target) {
      if (!_showsSegment(target.kind)) return false;
      final q = _query.trim().toLowerCase();
      if (q.isEmpty) return true;
      return target.label.toLowerCase().contains(q) ||
          target.subtitle.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  Widget _buildSliverSection(
    String title,
    List<_RadarTarget> targets,
    Future<void> Function(_RadarTarget) onTap,
  ) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            if (index == 0) return ZapSectionHeader(title: title, dim: true);
            final target = targets[index - 1];
            return Padding(
              padding: const EdgeInsets.only(bottom: ZapTokens.space12),
              child: _RadarTargetCard(
                target: target,
                onSend: () => onTap(target),
              ),
            );
          },
          childCount: targets.length + 1,
        ),
      ),
    );
  }
}

class _RadarHero extends StatelessWidget {
  final int count;

  const _RadarHero({required this.count});

  @override
  Widget build(BuildContext context) {
    return ZapCard(
      glow: ZapTokens.signalBlue,
      child: SizedBox(
        height: 136,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const ZapRadarPulse(size: 126, ringCount: 4),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$count',
                  style: ZapTokens.hero.copyWith(
                    color: ZapTokens.textFor(context),
                  ),
                ),
                const SizedBox(height: ZapTokens.space4),
                Text(
                  count == 1 ? 'SIGNAL NEARBY' : 'SIGNALS NEARBY',
                  style: ZapTokens.label.copyWith(
                    color: ZapTokens.mutedTextFor(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: ZapTokens.space8),
      child: ZapChip(label: label, isSelected: selected, onTap: onTap),
    );
  }
}

class _RadarTargetCard extends StatelessWidget {
  final _RadarTarget target;
  final VoidCallback onSend;

  const _RadarTargetCard({
    required this.target,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final color = switch (target.kind) {
      RadarFilterSegment.myDevices => ZapTokens.signalBlue,
      RadarFilterSegment.people => ZapTokens.signalPurple,
      RadarFilterSegment.guests => ZapTokens.signalAmber,
      RadarFilterSegment.all => ZapTokens.signalBlue,
    };

    return ZapCard(
      glow: color,
      child: Row(
        children: [
          ZapAvatar(size: 44, fallbackIcon: _iconFor(target)),
          const SizedBox(width: ZapTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  target.label,
                  style: ZapTokens.titleMd.copyWith(
                    color: ZapTokens.textFor(context),
                  ),
                ),
                const SizedBox(height: ZapTokens.space4),
                ZapStatusBadge(
                    status: ZapStatus.pending, label: target.subtitle),
              ],
            ),
          ),
          ZapButton(
            label: 'Send',
            variant: ZapButtonVariant.secondary,
            size: ZapButtonSize.sm,
            onTap: onSend,
          ),
        ],
      ),
    );
  }

  IconData _iconFor(_RadarTarget target) {
    if (target.kind == RadarFilterSegment.people) return LucideIcons.user;
    if (target.kind == RadarFilterSegment.guests) return LucideIcons.smartphone;
    final os = target.device?.os.toLowerCase() ?? '';
    if (os.contains('windows') || os.contains('mac')) return LucideIcons.laptop;
    return LucideIcons.smartphone;
  }
}

class _RadarTarget {
  final RadarFilterSegment kind;
  final String label;
  final String subtitle;
  final LocalNearbyPeer peer;
  final DeviceModel? device;
  final Friend? friend;

  const _RadarTarget({
    required this.kind,
    required this.label,
    required this.subtitle,
    required this.peer,
    this.device,
    this.friend,
  });
}

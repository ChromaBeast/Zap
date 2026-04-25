import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/app_shell/models/radar_filter_state.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/widgets/feedback/empty_state_widget.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class RadarScreen extends StatefulWidget {
  const RadarScreen({super.key});

  @override
  State<RadarScreen> createState() => _RadarScreenState();
}

class _RadarScreenState extends State<RadarScreen> {
  RadarFilterState _filterState = RadarFilterState.initial();

  void _refreshRadar(LocalNearbyService discovery) {
    discovery.startWatchingNearby();
    setState(() {
      _filterState = _filterState.copyWith(refreshedAt: DateTime.now());
    });
  }

  @override
  Widget build(BuildContext context) {
    final authService = Get.find<AuthService>();
    final friendsService = Get.find<FriendsService>();
    final deviceService = Get.find<DeviceService>();
    final discovery = Get.find<OfflineNearbyService>();
    final nativeDiscovery = Get.find<NearbyNativeTransportService>();
    final remoteShare = Get.find<RemoteShareController>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AppScreenBackground(
        child: SafeArea(
          child: ResponsiveContent(
            child: Obx(() {
              final myUid = authService.currentUser?.uid;
              final deviceById = {
                for (final device in deviceService.myDevices) device.id: device,
              };
              final friendByUid = {
                for (final friend in friendsService.friends)
                  friend.friendUserId: friend,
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
                    _RadarTarget.device(
                      label: matchedDevice.name,
                      subtitle: 'My Device',
                      peer: peer,
                      device: matchedDevice,
                    ),
                  );
                  continue;
                }
                if (matchedFriend != null) {
                  nearbyContacts.add(
                    _RadarTarget.friend(
                      label: _friendLabel(matchedFriend),
                      subtitle: 'Nearby Contact',
                      peer: peer,
                      friend: matchedFriend,
                    ),
                  );
                  continue;
                }
                nearbyGuests.add(
                  _RadarTarget.guest(
                    label: peer.displayName,
                    subtitle: 'Nearby Device',
                    peer: peer,
                  ),
                );
              }

              final filteredDevices = _applyFilters(nearbyDevices);
              final filteredContacts = _applyFilters(nearbyContacts);
              final filteredGuests = _applyFilters(nearbyGuests);

              if (nearbyDevices.isEmpty &&
                  nearbyContacts.isEmpty &&
                  nearbyGuests.isEmpty) {
                return Center(
                  child: EmptyStateWidget(
                    title: 'Radar is quiet',
                    message: 'Nearby people and devices will appear here when '
                        'local discovery finds them.',
                    icon: Icons.radar_rounded,
                  ),
                );
              }

              return CustomScrollView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 24, 0, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Radar',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'One tap sends to the fastest nearby route available.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.72),
                                ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            onChanged: (value) {
                              setState(() {
                                _filterState =
                                    _filterState.copyWith(query: value);
                              });
                            },
                            decoration: InputDecoration(
                              hintText: 'Filter by name or device',
                              prefixIcon: const Icon(Icons.search_rounded),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _FilterChip(
                                label: 'All',
                                selected: _filterState.segment ==
                                    RadarFilterSegment.all,
                                onTap: () => setState(() {
                                  _filterState = _filterState.copyWith(
                                    segment: RadarFilterSegment.all,
                                  );
                                }),
                              ),
                              _FilterChip(
                                label: 'My Devices',
                                selected: _filterState.segment ==
                                    RadarFilterSegment.myDevices,
                                onTap: () => setState(() {
                                  _filterState = _filterState.copyWith(
                                    segment: RadarFilterSegment.myDevices,
                                  );
                                }),
                              ),
                              _FilterChip(
                                label: 'People',
                                selected: _filterState.segment ==
                                    RadarFilterSegment.people,
                                onTap: () => setState(() {
                                  _filterState = _filterState.copyWith(
                                    segment: RadarFilterSegment.people,
                                  );
                                }),
                              ),
                              _FilterChip(
                                label: 'Guests',
                                selected: _filterState.segment ==
                                    RadarFilterSegment.guests,
                                onTap: () => setState(() {
                                  _filterState = _filterState.copyWith(
                                    segment: RadarFilterSegment.guests,
                                  );
                                }),
                              ),
                              FilterChip(
                                label: const Text('Online only'),
                                selected: _filterState.onlyOnline,
                                onSelected: (selected) => setState(() {
                                  _filterState = _filterState.copyWith(
                                      onlyOnline: selected);
                                }),
                              ),
                              ActionChip(
                                avatar:
                                    const Icon(Icons.refresh_rounded, size: 18),
                                label: const Text('Refresh'),
                                onPressed: () => _refreshRadar(discovery),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Last refresh: ${DateFormat('MMM d, h:mm a').format(_filterState.refreshedAt)}',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.62),
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (filteredDevices.isNotEmpty &&
                      (_filterState.segment == RadarFilterSegment.all ||
                          _filterState.segment == RadarFilterSegment.myDevices))
                    _RadarSection(
                      title: 'My Devices Nearby',
                      targets: filteredDevices,
                      onTap: (target) =>
                          remoteShare.pickAndSendToDevice(target.device!),
                    ),
                  if (filteredContacts.isNotEmpty &&
                      (_filterState.segment == RadarFilterSegment.all ||
                          _filterState.segment == RadarFilterSegment.people))
                    _RadarSection(
                      title: 'People Nearby',
                      targets: filteredContacts,
                      onTap: (target) => remoteShare
                          .sendSelectedFilesToNearbyPeer(target.peer),
                    ),
                  if (filteredGuests.isNotEmpty &&
                      (_filterState.segment == RadarFilterSegment.all ||
                          _filterState.segment == RadarFilterSegment.guests))
                    _RadarSection(
                      title: 'Other Nearby',
                      targets: filteredGuests,
                      onTap: (target) => remoteShare
                          .sendSelectedFilesToNearbyPeer(target.peer),
                    ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 112),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  List<_RadarTarget> _applyFilters(List<_RadarTarget> targets) {
    final query = _filterState.query.trim().toLowerCase();
    final filtered = targets.where((target) {
      if (_filterState.onlyOnline && target.peer.isExpired) {
        return false;
      }
      if (query.isEmpty) return true;
      final searchable = '${target.label} ${target.subtitle}'.toLowerCase();
      return searchable.contains(query);
    }).toList(growable: false);

    if (_filterState.sortMode == RadarSortMode.name) {
      filtered.sort(
          (a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
    }
    return filtered;
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _RadarSection extends StatelessWidget {
  const _RadarSection({
    required this.title,
    required this.targets,
    required this.onTap,
  });

  final String title;
  final List<_RadarTarget> targets;
  final Future<void> Function(_RadarTarget target) onTap;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.8),
                  ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: targets
                  .map(
                    (target) => _RadarTargetCard(
                      target: target,
                      onTap: () => onTap(target),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
        ),
      ),
    );
  }
}

class _RadarTargetCard extends StatelessWidget {
  const _RadarTargetCard({
    required this.target,
    required this.onTap,
  });

  final _RadarTarget target;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 156,
      child: Material(
        color: theme.cardColor.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            unawaited(onTap());
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: _RadarAvatar(target: target),
                ),
                const SizedBox(height: 14),
                Text(
                  target.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  target.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.64),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _radarAccent(target.kind).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    target.peer.publicKey == 'nearby-native'
                        ? 'Native Nearby'
                        : 'Nearby',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: _radarAccent(target.kind),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RadarAvatar extends StatelessWidget {
  const _RadarAvatar({required this.target});

  final _RadarTarget target;

  @override
  Widget build(BuildContext context) {
    final accent = _radarAccent(target.kind);
    return CircleAvatar(
      radius: 28,
      backgroundColor: accent.withValues(alpha: 0.14),
      child: target.kind == _RadarTargetKind.friend
          ? Text(
              target.label.characters.first.toUpperCase(),
              style: TextStyle(
                color: accent,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            )
          : Icon(
              target.kind == _RadarTargetKind.device
                  ? _deviceIcon(target.device?.os ?? '')
                  : Icons.wifi_tethering_rounded,
              size: 28,
              color: accent,
            ),
    );
  }
}

enum _RadarTargetKind {
  device,
  friend,
  guest,
}

class _RadarTarget {
  const _RadarTarget._({
    required this.kind,
    required this.label,
    required this.subtitle,
    required this.peer,
    this.device,
    this.friend,
  });

  factory _RadarTarget.device({
    required String label,
    required String subtitle,
    required LocalNearbyPeer peer,
    required DeviceModel device,
  }) {
    return _RadarTarget._(
      kind: _RadarTargetKind.device,
      label: label,
      subtitle: subtitle,
      peer: peer,
      device: device,
    );
  }

  factory _RadarTarget.friend({
    required String label,
    required String subtitle,
    required LocalNearbyPeer peer,
    required Friend friend,
  }) {
    return _RadarTarget._(
      kind: _RadarTargetKind.friend,
      label: label,
      subtitle: subtitle,
      peer: peer,
      friend: friend,
    );
  }

  factory _RadarTarget.guest({
    required String label,
    required String subtitle,
    required LocalNearbyPeer peer,
  }) {
    return _RadarTarget._(
      kind: _RadarTargetKind.guest,
      label: label,
      subtitle: subtitle,
      peer: peer,
    );
  }

  final _RadarTargetKind kind;
  final String label;
  final String subtitle;
  final LocalNearbyPeer peer;
  final DeviceModel? device;
  final Friend? friend;
}

Color _radarAccent(_RadarTargetKind kind) {
  switch (kind) {
    case _RadarTargetKind.device:
      return const Color(0xFF135BEC);
    case _RadarTargetKind.friend:
      return const Color(0xFF2EAD62);
    case _RadarTargetKind.guest:
      return const Color(0xFF00A99D);
  }
}

IconData _deviceIcon(String os) {
  switch (os.toLowerCase()) {
    case 'android':
      return Icons.phone_android_rounded;
    case 'ios':
      return Icons.phone_iphone_rounded;
    case 'windows':
      return Icons.laptop_windows_rounded;
    case 'macos':
      return Icons.laptop_mac_rounded;
    case 'web':
      return Icons.language_rounded;
    default:
      return Icons.devices_other_rounded;
  }
}

String _friendLabel(Friend friend) {
  if (friend.friendDisplayName.trim().isNotEmpty) {
    return friend.friendDisplayName.trim();
  }
  final email = friend.friendEmail.trim();
  if (email.contains('@')) {
    return email.split('@').first;
  }
  return email.isNotEmpty ? email : 'Friend';
}

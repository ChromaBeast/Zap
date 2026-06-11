import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:intl/intl.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/app_shell/models/radar_filter_state.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/widgets/feedback/empty_state_widget.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

part 'radar_screen_components.dart';
part 'radar_screen_filtering.dart';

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
    final authService = Zap.find<AuthService>();
    final friendsService = Zap.find<FriendsService>();
    final deviceService = Zap.find<DeviceService>();
    final discovery = Zap.find<OfflineNearbyService>();
    final nativeDiscovery = Zap.find<NearbyNativeTransportService>();
    final remoteShare = Zap.find<RemoteShareWorkflow>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AppScreenBackground(
        child: SafeArea(
          child: ResponsiveContent(
            child: AppSignalBuilder(() {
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
                  SliverToBoxAdapter(
                    child: _RadarDiscoveryCenter(
                      targets: [
                        ...filteredDevices,
                        ...filteredContacts,
                        ...filteredGuests,
                      ],
                      scanning: discovery.isDiscoverable.value ||
                          nativeDiscovery.nearbyPeers.isNotEmpty,
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  if (filteredDevices.isNotEmpty &&
                      (_filterState.segment == RadarFilterSegment.all ||
                          _filterState.segment == RadarFilterSegment.myDevices))
                    _RadarSection(
                      title: 'My Devices Nearby',
                      targets: filteredDevices,
                      onTap: (target) => _showQuickTransferSheet(
                        context,
                        target: target,
                        remoteShare: remoteShare,
                      ),
                    ),
                  if (filteredContacts.isNotEmpty &&
                      (_filterState.segment == RadarFilterSegment.all ||
                          _filterState.segment == RadarFilterSegment.people))
                    _RadarSection(
                      title: 'People Nearby',
                      targets: filteredContacts,
                      onTap: (target) => _showQuickTransferSheet(
                        context,
                        target: target,
                        remoteShare: remoteShare,
                      ),
                    ),
                  if (filteredGuests.isNotEmpty &&
                      (_filterState.segment == RadarFilterSegment.all ||
                          _filterState.segment == RadarFilterSegment.guests))
                    _RadarSection(
                      title: 'Other Nearby',
                      targets: filteredGuests,
                      onTap: (target) => _showQuickTransferSheet(
                        context,
                        target: target,
                        remoteShare: remoteShare,
                      ),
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
}

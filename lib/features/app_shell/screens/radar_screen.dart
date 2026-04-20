import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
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

class RadarScreen extends StatelessWidget {
  const RadarScreen({super.key});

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
                final matchedFriend =
                    peer.uid == null ? null : friendByUid[peer.uid!];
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
                        ],
                      ),
                    ),
                  ),
                  if (nearbyDevices.isNotEmpty)
                    _RadarSection(
                      title: 'My Devices Nearby',
                      targets: nearbyDevices,
                      onTap: (target) =>
                          remoteShare.pickAndSendToDevice(target.device!),
                    ),
                  if (nearbyContacts.isNotEmpty)
                    _RadarSection(
                      title: 'People Nearby',
                      targets: nearbyContacts,
                      onTap: (target) =>
                          remoteShare.sendSelectedFilesToNearbyPeer(target.peer),
                    ),
                  if (nearbyGuests.isNotEmpty)
                    _RadarSection(
                      title: 'Other Nearby',
                      targets: nearbyGuests,
                      onTap: (target) =>
                          remoteShare.sendSelectedFilesToNearbyPeer(target.peer),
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

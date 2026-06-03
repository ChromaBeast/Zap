import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/app_runtime.dart';

class DeviceCarousel extends StatelessWidget {
  const DeviceCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Zap.maybeFind<AuthService>();
    final friendsService = Zap.maybeFind<FriendsService>();
    final deviceService = Zap.maybeFind<DeviceService>();
    final discovery = Zap.maybeFind<OfflineNearbyService>();
    final nativeDiscovery = Zap.maybeFind<NearbyNativeTransportService>();
    final targetPrefs = Zap.maybeFind<SendTargetPreferencesService>();
    final remoteWorkflow = Zap.maybeFind<RemoteShareWorkflow>();

    if (authService == null ||
        friendsService == null ||
        deviceService == null ||
        discovery == null ||
        nativeDiscovery == null ||
        targetPrefs == null ||
        remoteWorkflow == null) {
      return const SizedBox.shrink();
    }

    return AppSignalBuilder(() {
      final devices = deviceService.myDevices;
      final deviceIds = devices.map((d) => d.id).toSet();

      final mergedPeers = <String, LocalNearbyPeer>{};
      for (final peer in discovery.nearbyPeers) {
        mergedPeers['${peer.uid}::${peer.deviceId}'] = peer;
      }
      for (final peer in nativeDiscovery.nearbyPeers) {
        mergedPeers['${peer.uid}::${peer.deviceId}'] = peer;
      }

      final peers = mergedPeers.values
          .where((peer) => !(peer.uid == authService.currentUser?.uid &&
              deviceIds.contains(peer.deviceId)))
          .toList(growable: false);

      final List<_CarouselTarget> allTargets = [];

      for (final peer in peers) {
        final lowerName = peer.displayName.toLowerCase();
        final isPc = lowerName.contains('windows') ||
            lowerName.contains('mac') ||
            lowerName.contains('pc') ||
            lowerName.contains('laptop');
        allTargets.add(
          _CarouselTarget(
            name: peer.displayName,
            os: isPc ? 'Windows/Mac' : 'Android',
            icon: isPc ? LucideIcons.laptop : LucideIcons.smartphone,
            onTap: () => remoteWorkflow.sendSelectedFilesToNearbyPeer(peer),
          ),
        );
      }

      for (final dev in devices) {
        final isPc = dev.os.toLowerCase().contains('windows') ||
            dev.os.toLowerCase().contains('mac');
        allTargets.add(
          _CarouselTarget(
            name: dev.name,
            os: dev.os,
            icon: isPc ? LucideIcons.laptop : LucideIcons.smartphone,
            onTap: () => remoteWorkflow.pickAndSendToDevice(dev),
          ),
        );
      }

      if (allTargets.isEmpty) {
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: ZapTokens.space20),
          child: ZapEmptyState(
            icon: Icon(LucideIcons.radar, size: 36),
            title: 'No Devices Nearby',
            subtitle: 'Searching for devices...',
          ),
        );
      }

      return SizedBox(
        height: 190,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20),
          itemCount: allTargets.length,
          itemBuilder: (context, index) {
            final target = allTargets[index];
            return Padding(
              padding: EdgeInsets.only(
                right: index == allTargets.length - 1 ? 0 : 12,
              ),
              child: SizedBox(
                width: 140,
                child: ZapCard(
                  elevated: true,
                  padding: const EdgeInsets.all(ZapTokens.space12),
                  onTap: target.onTap,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Center(
                        child: ZapRadarPulse(active: true, ringCount: 2, size: 40),
                      ),
                      Text(
                        target.name,
                        style: ZapTokens.titleMd.copyWith(
                          color: ZapTokens.textFor(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            target.icon,
                            size: 14,
                            color: ZapTokens.mutedTextFor(context),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              target.os,
                              style: ZapTokens.bodyMd.copyWith(
                                color: ZapTokens.mutedTextFor(context),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }
}

class _CarouselTarget {
  final String name;
  final String os;
  final IconData icon;
  final VoidCallback onTap;

  const _CarouselTarget({
    required this.name,
    required this.os,
    required this.icon,
    required this.onTap,
  });
}

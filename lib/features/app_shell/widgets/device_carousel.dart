import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'device_carousel_skeleton.dart';

class DeviceCarousel extends ConsumerWidget {
  const DeviceCarousel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(authServiceProvider);
    ref.watch(friendsServiceProvider);
    ref.watch(deviceServiceProvider);
    if (CapabilityDetector.hasNearbyDiscoverySupport()) {
      ref
        ..watch(localNearbyServiceProvider)
        ..watch(nearbyNativeTransportServiceProvider);
    }
    ref.watch(sendTargetPreferencesServiceProvider);
    ref.watch(remoteShareWorkflowProvider);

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
      return const DeviceCarouselSkeleton();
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
          .where((peer) => peer.deviceId != deviceService.currentDeviceId &&
              !deviceIds.contains(peer.deviceId))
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
            onTap: () => remoteWorkflow.sendSelectedFilesToNearbyPeer(peer),
          ),
        );
      }

      for (final dev in devices) {
        allTargets.add(
          _CarouselTarget(
            name: dev.name,
            os: dev.os,
            onTap: () => remoteWorkflow.pickAndSendToDevice(dev),
          ),
        );
      }

      if (allTargets.isEmpty) {
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppTokens.space20),
          child: AppEmptyState(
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
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space20),
          itemCount: allTargets.length,
          itemBuilder: (context, index) {
            final target = allTargets[index];
            return Padding(
              padding: EdgeInsets.only(
                right: index == allTargets.length - 1 ? 0 : 12,
              ),
              child: AppDeviceCard(
                name: target.name,
                meta: target.os,
                deviceIcon: target.os.toLowerCase().contains('windows') ||
                        target.os.toLowerCase().contains('mac')
                    ? Icons.laptop_mac
                    : Icons.phone_android,
                isReady: true,
                onTap: target.onTap,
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
  final VoidCallback onTap;

  const _CarouselTarget({
    required this.name,
    required this.os,
    required this.onTap,
  });
}

import 'dart:async';

import 'package:get/get.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_route_models.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_route_planner.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';

enum SmartTransferLane {
  local,
  remote,
}

class SmartTransferCoordinator extends GetxService {
  final SmartTransferAuthGateway _authService;
  final SmartTransferDeviceGateway _deviceService;
  final SmartTransferLocalGateway _localNearbyService;
  final SmartTransferRemoteGateway _remoteSendWorkflow;
  final SmartTransferRoutePlanner? _routePlanner;
  final LanDiscoveryService? _lanDiscoveryService;
  final LanDirectTransportService? _lanDirectTransportService;
  final NearbyNativeTransportService? _nearbyNativeTransportService;

  SmartTransferCoordinator({
    required SmartTransferAuthGateway authService,
    required SmartTransferDeviceGateway deviceService,
    required SmartTransferLocalGateway localNearbyService,
    required SmartTransferRemoteGateway remoteSendWorkflow,
    SmartTransferRoutePlanner? routePlanner,
    LanDiscoveryService? lanDiscoveryService,
    LanDirectTransportService? lanDirectTransportService,
    NearbyNativeTransportService? nearbyNativeTransportService,
  })  : _authService = authService,
        _deviceService = deviceService,
        _localNearbyService = localNearbyService,
        _remoteSendWorkflow = remoteSendWorkflow,
        _routePlanner = routePlanner ??
            (Get.isRegistered<SmartTransferRoutePlanner>()
                ? Get.find<SmartTransferRoutePlanner>()
                : null),
        _lanDiscoveryService = lanDiscoveryService ??
            (Get.isRegistered<LanDiscoveryService>()
                ? Get.find<LanDiscoveryService>()
                : null),
        _lanDirectTransportService = lanDirectTransportService ??
            (Get.isRegistered<LanDirectTransportService>()
                ? Get.find<LanDirectTransportService>()
                : null),
        _nearbyNativeTransportService = nearbyNativeTransportService ??
            (Get.isRegistered<NearbyNativeTransportService>()
                ? Get.find<NearbyNativeTransportService>()
                : null);

  @override
  void onInit() {
    super.onInit();
    _localNearbyService.startWatchingNearby();
    unawaited(_localNearbyService.startOwnDevicePresence());
  }

  Future<SmartTransferLane> sendToDevice(
    DeviceModel device,
    List<ShareableFile> files,
  ) async {
    _ensureAuthenticated();
    unawaited(_deviceService.refreshNetworkContext(syncToDatabase: false));
    if (_routePlanner == null) {
      final myUid = _authService.currentUserId;
      if (myUid != null) {
        final localPeer = await _localNearbyService.waitForDevicePeer(
          uid: myUid,
          deviceId: device.id,
        );
        if (localPeer != null) {
          final sent = await _localNearbyService.sendFilesToPeer(
            localPeer,
            files,
            silentFailure: true,
          );
          if (sent) return SmartTransferLane.local;
        }
      }
      await _remoteSendWorkflow.sendFilesToDeviceBatch(files, device);
      return SmartTransferLane.remote;
    }
    final route = await _routePlanner!.planForDevice(device);
    Get.log('SmartTransfer: planned route ${route.selectedRoute}'
        ' subtype=${route.connectionSubtype}'
        ' autoAccept=${route.autoAcceptPolicy.name}'
        ' sameLocalNetwork=${route.sameLocalNetwork}'
        ' fallback=${route.fallbackChain.join('>')}');

    if (route.selectedRoute == SmartTransferRouteKind.lan) {
      final myUid = _authService.currentUserId;
      final endpoint = myUid == null
          ? null
          : _lanDiscoveryService?.resolvedEndpointForDevice(myUid, device.id);
      final sent = await _lanDirectTransportService?.sendFilesToDevice(
            device,
            files,
            endpoint: endpoint,
            silentFailure: true,
          ) ??
          false;
      if (sent) {
        return SmartTransferLane.local;
      }
    }

    if (route.connectionSubtype ==
        SmartTransferConnectionSubtype.nearbyNative) {
      final myUid = _authService.currentUserId;
      if (myUid != null && _nearbyNativeTransportService != null) {
        final nativePeer =
            await _nearbyNativeTransportService!.waitForDevicePeer(
          uid: myUid,
          deviceId: device.id,
        );
        if (nativePeer != null) {
          final sent = await _nearbyNativeTransportService!.sendFilesToPeer(
            nativePeer,
            files,
            silentFailure: true,
          );
          if (sent) {
            return SmartTransferLane.local;
          }
        }
      }
    }

    if (route.selectedRoute == SmartTransferRouteKind.nearby ||
        route.fallbackChain.contains(SmartTransferRouteKind.nearby)) {
      final myUid = _authService.currentUserId;
      if (myUid != null) {
        final localPeer = await _localNearbyService.waitForDevicePeer(
          uid: myUid,
          deviceId: device.id,
        );
        if (localPeer != null) {
          final sent = await _localNearbyService.sendFilesToPeer(
            localPeer,
            files,
            silentFailure: true,
          );
          if (sent) {
            return SmartTransferLane.local;
          }
        }
      }
    }
    await _remoteSendWorkflow.sendFilesToDeviceBatch(files, device);
    return SmartTransferLane.remote;
  }

  Future<SmartTransferLane> sendToFriend(
    Friend friend,
    List<ShareableFile> files,
  ) async {
    unawaited(_deviceService.refreshNetworkContext(syncToDatabase: false));
    if (_routePlanner == null) {
      final localPeer =
          await _localNearbyService.waitForUserPeer(friend.friendUserId);
      if (localPeer != null) {
        final sent = await _localNearbyService.sendFilesToPeer(
          localPeer,
          files,
          silentFailure: true,
        );
        if (sent) return SmartTransferLane.local;
      }
      await _remoteSendWorkflow.sendFilesToFriendBatch(files, friend);
      return SmartTransferLane.remote;
    }
    final route = await _routePlanner!.planForFriend(friend);
    Get.log('SmartTransfer: planned route ${route.selectedRoute}'
        ' subtype=${route.connectionSubtype}'
        ' fallback=${route.fallbackChain.join('>')}');

    if (route.selectedRoute == SmartTransferRouteKind.nearby ||
        route.fallbackChain.contains(SmartTransferRouteKind.nearby)) {
      if (route.connectionSubtype ==
              SmartTransferConnectionSubtype.nearbyNative &&
          _nearbyNativeTransportService != null) {
        final nativePeer = await _nearbyNativeTransportService!.waitForUserPeer(
          friend.friendUserId,
        );
        if (nativePeer != null) {
          final sent = await _nearbyNativeTransportService!.sendFilesToPeer(
            nativePeer,
            files,
            silentFailure: true,
          );
          if (sent) {
            return SmartTransferLane.local;
          }
        }
      }
      final localPeer =
          await _localNearbyService.waitForUserPeer(friend.friendUserId);
      if (localPeer != null) {
        final sent = await _localNearbyService.sendFilesToPeer(
          localPeer,
          files,
          silentFailure: true,
        );
        if (sent) {
          return SmartTransferLane.local;
        }
      }
    }
    await _remoteSendWorkflow.sendFilesToFriendBatch(files, friend);
    return SmartTransferLane.remote;
  }

  Future<SmartTransferLane> sendToNearbyPeer(
    LocalNearbyPeer peer,
    List<ShareableFile> files,
  ) async {
    if (peer.publicKey == 'nearby-native' &&
        _nearbyNativeTransportService != null) {
      final sent = await _nearbyNativeTransportService!.sendFilesToPeer(
        peer,
        files,
        silentFailure: true,
      );
      if (sent) {
        return SmartTransferLane.local;
      }
    }
    await _localNearbyService.sendFilesToPeer(peer, files);
    return SmartTransferLane.local;
  }

  void _ensureAuthenticated() {
    if (_authService.currentUserId == null) {
      throw StateError('Sign in required to send files.');
    }
  }
}

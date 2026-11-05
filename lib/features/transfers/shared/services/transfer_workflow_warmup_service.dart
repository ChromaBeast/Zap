import 'dart:async';

import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/cloud_functions/cloud_functions_warmup.dart';

class TransferWorkflowWarmupService {
  TransferWorkflowWarmupService({
    DeviceService? deviceService,
    Future<void> Function()? prewarmConnectionResources,
    CloudFunctionsWarmup? functionsWarmup,
  })  : _deviceService = deviceService,
        _prewarmConnectionResources = prewarmConnectionResources,
        _functionsWarmup = functionsWarmup ?? CloudFunctionsWarmup();

  final DeviceService? _deviceService;
  final Future<void> Function()? _prewarmConnectionResources;
  final CloudFunctionsWarmup _functionsWarmup;
  Future<void>? _controllerWarmupFuture;
  Future<void>? _connectivityWarmupFuture;

  bool get hasWarmControllers => _hasResolved<FriendsService>();

  bool _hasResolved<T>() => Zap.isRegistered<T>() && Zap.isPrepared<T>();

  Future<void> warmControllers() {
    return _controllerWarmupFuture ??= _warmControllers();
  }

  Future<void> warmConnectivity() {
    final future = _connectivityWarmupFuture;
    if (future != null) return future;

    final inFlight = _warmConnectivity();
    _connectivityWarmupFuture = inFlight.whenComplete(() {
      _connectivityWarmupFuture = null;
    });
    return _connectivityWarmupFuture!;
  }

  Future<void> _warmControllers() async {
    final friendsService = _resolveRegistered<FriendsService>();
    if (friendsService != null) {
      try {
        await friendsService.loadCachedFriends();
      } catch (e) {
        Zap.log(
          'TransferWorkflowWarmupService: loadCachedFriends failed: $e',
        );
      }
      friendsService.ensureListening();
    }
  }

  Future<void> _warmConnectivity() async {
    final deviceService = _deviceService ?? Zap.find<DeviceService>();
    final prewarmConnectionResources = _prewarmConnectionResources ??
        () => Zap.find<WebRTCManager>().prewarmConnectionResources();

    await Future.wait([
      _bestEffort(
        'refreshNetworkContext',
        () => deviceService.refreshNetworkContext(syncToDatabase: false),
      ),
      _bestEffort('prewarmConnectionResources', prewarmConnectionResources),
      _bestEffort('cloudFunctionsWarmup', _functionsWarmup.warm),
      _bestEffort('lanDiscoveryProbe', () async {
        final discovery = _resolveRegistered<LanDiscoveryService>();
        await discovery?.probeNow();
      }),
      _bestEffort('lanDirectHosting', () async {
        final lan = _resolveRegistered<LanDirectTransportService>();
        await lan?.startHosting();
      }),
      _bestEffort('nearbyNativeStart', () async {
        final nearby = _resolveRegistered<NearbyNativeTransportService>();
        await nearby?.start();
      }),
      _bestEffort('offlineNearbyPresence', () async {
        final nearby = _resolveRegistered<LocalNearbyService>();
        nearby?.startWatchingNearby();
        await nearby?.startOwnDevicePresence();
      }),
    ]);
  }

  Future<void> _bestEffort(
    String label,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } catch (error) {
      Zap.log('TransferWorkflowWarmupService: $label failed: $error');
    }
  }

  T? _resolveRegistered<T>() {
    if (!Zap.isRegistered<T>()) return null;
    try {
      return Zap.find<T>();
    } catch (e) {
      Zap.log('TransferWorkflowWarmupService: failed to resolve $T: $e');
      return null;
    }
  }
}

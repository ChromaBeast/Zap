import 'dart:async';

import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/shared/services/device/device_service.dart';

class TransferWorkflowWarmupService {
  TransferWorkflowWarmupService({
    DeviceService? deviceService,
    Future<void> Function()? prewarmConnectionResources,
  })  : _deviceService = deviceService,
        _prewarmConnectionResources = prewarmConnectionResources;

  final DeviceService? _deviceService;
  final Future<void> Function()? _prewarmConnectionResources;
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
      deviceService.refreshNetworkContext(syncToDatabase: false).catchError((
        error,
      ) {
        Zap.log(
          'TransferWorkflowWarmupService: refreshNetworkContext failed: '
          '$error',
        );
      }),
      prewarmConnectionResources().catchError((error) {
        Zap.log(
          'TransferWorkflowWarmupService: prewarmConnectionResources failed: '
          '$error',
        );
      }),
    ]);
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

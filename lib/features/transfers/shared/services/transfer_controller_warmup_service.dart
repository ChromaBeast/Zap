import 'dart:async';

import 'package:get/get.dart';
import 'package:unishare_app/features/friends/services/friends/friends_service.dart';
import 'package:unishare_app/features/transfers/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:unishare_app/shared/services/device/device_service.dart';

class TransferControllerWarmupService {
  TransferControllerWarmupService({
    DeviceService? deviceService,
    Future<void> Function()? prewarmConnectionResources,
  })  : _deviceService = deviceService,
        _prewarmConnectionResources = prewarmConnectionResources;

  final DeviceService? _deviceService;
  final Future<void> Function()? _prewarmConnectionResources;
  Future<void>? _controllerWarmupFuture;
  Future<void>? _connectivityWarmupFuture;

  bool get hasWarmControllers =>
      _hasResolved<FriendsService>() &&
      _hasResolved<FriendShareController>() &&
      _hasResolved<RemoteShareController>();

  bool _hasResolved<T>() => Get.isRegistered<T>() && !Get.isPrepared<T>();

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
        Get.log(
          'TransferControllerWarmupService: loadCachedFriends failed: $e',
        );
      }
      friendsService.ensureListening();
    }

    _resolveRegistered<FriendShareController>();
    _resolveRegistered<RemoteShareController>();

    unawaited(warmConnectivity());
  }

  Future<void> _warmConnectivity() async {
    final deviceService = _deviceService ?? Get.find<DeviceService>();
    final prewarmConnectionResources = _prewarmConnectionResources ??
        () => Get.find<WebRTCManager>().prewarmConnectionResources();

    await Future.wait([
      deviceService.refreshNetworkContext(syncToDatabase: false).catchError((
        error,
      ) {
        Get.log(
          'TransferControllerWarmupService: refreshNetworkContext failed: '
          '$error',
        );
      }),
      prewarmConnectionResources().catchError((error) {
        Get.log(
          'TransferControllerWarmupService: prewarmConnectionResources failed: '
          '$error',
        );
      }),
    ]);
  }

  T? _resolveRegistered<T>() {
    if (!Get.isRegistered<T>()) return null;
    try {
      return Get.find<T>();
    } catch (e) {
      Get.log('TransferControllerWarmupService: failed to resolve $T: $e');
      return null;
    }
  }
}

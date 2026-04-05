import 'dart:async';

import 'package:get/get.dart';
import 'package:unishare_app/features/friends/services/friends/friends_service.dart';
import 'package:unishare_app/features/transfers/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:unishare_app/shared/services/device/device_service.dart';

class TransferControllerWarmupService {
  Future<void>? _warmupFuture;

  bool get hasWarmControllers =>
      _hasResolved<FriendsService>() &&
      _hasResolved<FriendShareController>() &&
      _hasResolved<RemoteShareController>();

  bool _hasResolved<T>() => Get.isRegistered<T>() && !Get.isPrepared<T>();

  Future<void> warmControllers() {
    return _warmupFuture ??= _warmControllers();
  }

  Future<void> _warmControllers() async {
    final friendsService = Get.find<FriendsService>();
    try {
      await friendsService.loadCachedFriends();
    } catch (e) {
      Get.log('TransferControllerWarmupService: loadCachedFriends failed: $e');
    }
    friendsService.ensureListening();

    Get.find<FriendShareController>();
    Get.find<RemoteShareController>();

    unawaited(Get.find<DeviceService>()
        .refreshNetworkContext(
      syncToDatabase: false,
    )
        .catchError((e) {
      Get.log(
        'TransferControllerWarmupService: refreshNetworkContext failed: $e',
      );
    }));
    unawaited(Get.find<WebRTCManager>().prewarmConnectionResources().catchError(
      (e) {
        Get.log(
          'TransferControllerWarmupService: prewarmConnectionResources failed: $e',
        );
      },
    ));
  }
}

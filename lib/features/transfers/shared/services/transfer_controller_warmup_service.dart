import 'dart:async';

import 'package:get/get.dart';
import 'package:unishare_app/features/friends/services/friends/friends_service.dart';
import 'package:unishare_app/features/transfers/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';

class TransferControllerWarmupService {
  bool get hasWarmControllers =>
      _hasResolved<FriendsService>() &&
      _hasResolved<FriendShareController>() &&
      _hasResolved<RemoteShareController>();

  bool _hasResolved<T>() => Get.isRegistered<T>() && !Get.isPrepared<T>();

  void warmControllers() {
    final friendsService = Get.find<FriendsService>();
    unawaited(friendsService.loadCachedFriends());
    friendsService.ensureListening();

    Get.find<FriendShareController>();
    Get.find<RemoteShareController>();
  }
}

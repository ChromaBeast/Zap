import 'dart:async';

import 'package:get/get.dart';
import 'package:unishare_app/app/bindings/authenticated_session_binding.dart';
import 'package:unishare_app/features/app_shell/controllers/main_controller.dart';
import 'package:unishare_app/features/friends/bindings/friends_binding.dart';
import 'package:unishare_app/features/friends/controllers/friends_controller.dart';
import 'package:unishare_app/features/friends/services/friends/friends_service.dart';
import 'package:unishare_app/features/transfers/friend_share/bindings/friend_share_binding.dart';
import 'package:unishare_app/features/transfers/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/features/transfers/friend_share/services/friend_share_runtime_service.dart';
import 'package:unishare_app/features/transfers/history/bindings/history_binding.dart';
import 'package:unishare_app/features/transfers/history/controllers/history_controller.dart';
import 'package:unishare_app/features/transfers/local_share/bindings/local_share_binding.dart';
import 'package:unishare_app/features/transfers/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/transfers/remote_share/bindings/remote_share_binding.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer_controller_warmup_service.dart';
import 'package:unishare_app/shared/services/system/history/history_service.dart';

class AppShellBinding extends Bindings {
  @override
  void dependencies() {
    AuthenticatedSessionBinding().dependencies();

    if (!Get.isRegistered<MainController>()) {
      Get.put(MainController(), permanent: true);
    }

    FriendsBinding().dependencies();
    final friendsService = Get.find<FriendsService>();
    unawaited(friendsService.loadCachedFriends());
    friendsService.ensureListening();

    HistoryBinding().dependencies();
    LocalShareBinding().dependencies();
    FriendShareBinding().dependencies();
    RemoteShareBinding().dependencies();

    if (!Get.isRegistered<TransferControllerWarmupService>()) {
      Get.put(TransferControllerWarmupService(), permanent: true);
    }
  }

  static Future<void> disposeDependencies() async {
    await _deleteIfRegistered<TransferControllerWarmupService>();
    await _deleteIfRegistered<RemoteShareController>();
    await _deleteIfRegistered<LocalShareController>();
    await _deleteIfRegistered<FriendShareController>();
    await _deleteIfRegistered<FriendShareRuntimeService>();
    await _deleteIfRegistered<HistoryController>();
    await _deleteIfRegistered<HistoryService>();
    await _deleteIfRegistered<FriendsController>();
    await _deleteIfRegistered<FriendsService>();
    await _deleteIfRegistered<MainController>();
  }

  static Future<void> _deleteIfRegistered<T>() async {
    if (Get.isRegistered<T>()) {
      await Get.delete<T>(force: true);
    }
  }
}

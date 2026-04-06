import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/bindings/authenticated_session_binding.dart';
import 'package:unishare_app/features/app_shell/controllers/main_controller.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/features/friends/bindings/friends_binding.dart';
import 'package:unishare_app/features/friends/controllers/friends_controller.dart';
import 'package:unishare_app/features/friends/services/friends/friends_service.dart';
import 'package:unishare_app/features/transfers/friend_share/bindings/friend_share_binding.dart';
import 'package:unishare_app/features/transfers/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/features/transfers/friend_share/services/friend_share_runtime_service.dart';
import 'package:unishare_app/features/transfers/history/bindings/history_binding.dart';
import 'package:unishare_app/features/transfers/history/controllers/history_controller.dart';
import 'package:unishare_app/features/transfers/remote_share/bindings/remote_share_binding.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/features/transfers/shared/services/smart_transfer_coordinator.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/workflow/remote_send_workflow_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer_controller_warmup_service.dart';
import 'package:unishare_app/shared/services/device/device_service.dart';
import 'package:unishare_app/shared/services/system/history/history_service.dart';

class AppShellBinding extends Bindings {
  static bool _deferredTasksScheduled = false;

  @override
  void dependencies() {
    AuthenticatedSessionBinding().dependencies();

    if (!Get.isRegistered<MainController>()) {
      Get.put(MainController(), permanent: true);
    }

    FriendsBinding().dependencies();
    HistoryBinding().dependencies();
    FriendShareBinding().dependencies();
    RemoteShareBinding().dependencies();
    if (!Get.isRegistered<SmartTransferCoordinator>()) {
      Get.lazyPut<SmartTransferCoordinator>(
        () => SmartTransferCoordinator(
          authService: Get.find<AuthService>(),
          deviceService: Get.find<DeviceService>(),
          localNearbyService: Get.find<LocalNearbyService>(),
          remoteSendWorkflow: Get.find<RemoteSendWorkflowService>(),
        ),
      );
    }

    if (!Get.isRegistered<TransferControllerWarmupService>()) {
      Get.put(TransferControllerWarmupService(), permanent: true);
    }
    unawaited(Get.find<TransferControllerWarmupService>().warmControllers());
    unawaited(Get.find<TransferControllerWarmupService>().warmConnectivity());

    _scheduleDeferredTasks();
  }

  static Future<void> disposeDependencies() async {
    _deferredTasksScheduled = false;

    await _deleteIfRegistered<TransferControllerWarmupService>();
    await _deleteIfRegistered<SmartTransferCoordinator>();
    await _deleteIfRegistered<RemoteShareController>();
    await _deleteIfRegistered<FriendShareController>();
    await _deleteIfRegistered<FriendShareRuntimeService>();
    await _deleteIfRegistered<HistoryController>();
    await _deleteIfRegistered<HistoryService>();
    await _deleteIfRegistered<FriendsController>();
    await _deleteIfRegistered<FriendsService>();
    await _deleteIfRegistered<MainController>();
  }

  void _scheduleDeferredTasks() {
    if (_deferredTasksScheduled) return;
    _deferredTasksScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<FriendsService>()) {
        final friendsService = Get.find<FriendsService>();
        unawaited(friendsService.loadCachedFriends());
        friendsService.ensureListening();
      }
    });
  }

  static Future<void> _deleteIfRegistered<T>() async {
    if (Get.isRegistered<T>()) {
      await Get.delete<T>(force: true);
    }
  }
}

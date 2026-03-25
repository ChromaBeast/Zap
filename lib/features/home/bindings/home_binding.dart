import 'package:get/get.dart';
import 'package:unishare_app/core/services/sharing/friends/friends_service.dart';
import 'package:unishare_app/features/friends/controllers/friends_controller.dart';
import 'package:unishare_app/features/history/controllers/history_controller.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/main/controllers/main_controller.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // permanent: true prevents GetX from auto-disposing when a tab unmounts
    if (!Get.isRegistered<MainController>()) {
      Get.put<MainController>(MainController(), permanent: true);
    }
    if (!Get.isRegistered<RemoteShareController>()) {
      Get.put<RemoteShareController>(RemoteShareController(), permanent: true);
    }
    if (!Get.isRegistered<FriendsService>()) {
      Get.put<FriendsService>(FriendsService(), permanent: true);
    }
    if (!Get.isRegistered<FriendsController>()) {
      Get.put<FriendsController>(FriendsController(), permanent: true);
    }
    if (!Get.isRegistered<LocalShareController>()) {
      Get.put<LocalShareController>(LocalShareController(), permanent: true);
    }
    // HistoryService is registered at startup; HistoryController needs permanent too
    if (!Get.isRegistered<HistoryController>()) {
      Get.put<HistoryController>(HistoryController(), permanent: true);
    }
  }
}


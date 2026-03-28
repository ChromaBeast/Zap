import 'package:get/get.dart';
import 'package:unishare_app/features/transfers/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/features/transfers/friend_share/services/friend_share_runtime_service.dart';

class FriendShareBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<FriendShareRuntimeService>()) {
      Get.lazyPut<FriendShareRuntimeService>(() => FriendShareRuntimeService());
    }
    if (!Get.isRegistered<FriendShareController>()) {
      Get.lazyPut<FriendShareController>(() => FriendShareController());
    }
  }
}

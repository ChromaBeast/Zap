import 'package:get/get.dart';
import 'package:unishare_app/features/friends/services/friends/friends_service.dart';
import 'package:unishare_app/features/friends/controllers/friends_controller.dart';

class FriendsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<FriendsService>()) {
      Get.put(FriendsService(), permanent: true);
    }
    if (!Get.isRegistered<FriendsController>()) {
      Get.put(FriendsController(), permanent: true);
    }
  }
}

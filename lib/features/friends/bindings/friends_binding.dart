import 'package:get/get.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/friends/controllers/friends_controller.dart';

class FriendsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<FriendsService>()) {
      Get.lazyPut<FriendsService>(() => FriendsService());
    }
    if (!Get.isRegistered<FriendsController>()) {
      Get.lazyPut<FriendsController>(() => FriendsController());
    }
  }
}

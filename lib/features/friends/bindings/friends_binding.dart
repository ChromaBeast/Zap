import 'package:get/get.dart';
import 'package:unishare_app/core/services/sharing/friends/friends_service.dart';
import 'package:unishare_app/features/friends/controllers/friends_controller.dart';

class FriendsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FriendsService>(() => FriendsService(), fenix: true);
    Get.lazyPut<FriendsController>(() => FriendsController(), fenix: true);
  }
}


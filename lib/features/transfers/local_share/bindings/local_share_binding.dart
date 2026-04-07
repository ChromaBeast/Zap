import 'package:get/get.dart';
import 'package:zap/features/transfers/local_share/controllers/local_share_controller.dart';

class LocalShareBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<LocalShareController>()) {
      Get.put(LocalShareController(), permanent: true);
    }
  }
}

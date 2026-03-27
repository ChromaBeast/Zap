import 'package:get/get.dart';
import 'package:unishare_app/features/transfers/local_share/controllers/local_share_controller.dart';

class LocalShareBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<LocalShareController>()) {
      Get.put(LocalShareController(), permanent: true);
    }
  }
}

import 'package:get/get.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_controller.dart';

class RemoteShareBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<RemoteShareController>()) {
      Get.lazyPut<RemoteShareController>(() => RemoteShareController());
    }
  }
}

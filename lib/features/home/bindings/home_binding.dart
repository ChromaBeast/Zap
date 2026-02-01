import 'package:get/get.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => LocalShareController());
    Get.put(
        RemoteShareController()); // Eager init to listen for incoming transfers
  }
}

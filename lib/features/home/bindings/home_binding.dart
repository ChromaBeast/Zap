import 'package:get/get.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
        RemoteShareController()); // Eager init to listen for incoming transfers
  }
}
